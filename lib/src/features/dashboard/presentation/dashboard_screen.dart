import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pterodactyl_mobile/src/features/auth/presentation/cloudflare_access_screen.dart';
import 'package:pterodactyl_mobile/src/features/components/navigation/dashboard/dashboard_error.dart';
import 'package:pterodactyl_mobile/src/features/components/navigation/dashboard/dashboard_navigation.dart';
import 'package:pterodactyl_mobile/src/features/components/navigation/dashboard/tabs/tab_view.dart';
import 'package:pterodactyl_mobile/src/features/credentials/models/active_account.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/models/dashboard_server.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/di/providers.dart';
import '../../../core/errors/app_exception.dart';
import '../../auth/presentation/login_screen.dart';
import '../dashboard_service.dart';

typedef CloudflareAccessLauncher =
    Future<bool> Function(BuildContext context, Uri baseUri);

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({this.cloudflareAccessLauncher, super.key});

  final CloudflareAccessLauncher? cloudflareAccessLauncher;

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen>
    with WidgetsBindingObserver {
  static const _statsRefreshInterval = Duration(seconds: 8);

  DashboardSnapshot? _snapshot;
  Object? _loadError;
  Timer? _statsRefreshTimer;
  int _selectedTab = 0;
  bool _loading = false;
  bool _statsRefreshInFlight = false;
  bool _appInForeground = true;
  bool _cloudflareAccessInProgress = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_reload());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cancelStatsRefreshTimer();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _appInForeground = state == AppLifecycleState.resumed;
    _syncStatsRefreshTimer();
  }

  Future<void> _reload() async {
    _cancelStatsRefreshTimer();
    setState(() {
      _loading = true;
      _loadError = null;
    });

    try {
      final active = await ref.read(activeAccountProvider.future);
      if (!mounted) return;
      if (active == null) {
        context.go('/login');
        return;
      }

      final snapshot = await _loadDashboard(active);
      if (!mounted) return;

      setState(() {
        _snapshot = snapshot;
        _loadError = null;
      });
    } on Object catch (error) {
      if (!mounted) return;
      if (_snapshot == null) {
        setState(() => _loadError = error);
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
        _syncStatsRefreshTimer();
      }
    }
  }

  Future<DashboardSnapshot> _loadDashboard(
    ActiveAccount active, {
    bool allowCloudflareRefresh = true,
  }) {
    return _runDashboardRequest(
      active,
      (service) => service.load(active),
      allowCloudflareRefresh: allowCloudflareRefresh,
    );
  }

  Future<DashboardSnapshot> _refreshDashboardStats(
    DashboardSnapshot current, {
    bool allowCloudflareRefresh = true,
  }) {
    return _runDashboardRequest(
      current.activeAccount,
      (service) => service.refreshStats(current),
      allowCloudflareRefresh: allowCloudflareRefresh,
    );
  }

  Future<T> _runDashboardRequest<T>(
    ActiveAccount active,
    Future<T> Function(DashboardService service) request, {
    bool allowCloudflareRefresh = true,
  }) async {
    try {
      return await request(ref.read(dashboardServiceProvider));
    } on CloudflareAccessException catch (error) {
      if (error.state == CloudflareAccessState.accessLoginRequired &&
          allowCloudflareRefresh) {
        final refreshed = await _refreshCloudflareAccess(active);
        if (refreshed) {
          return _runDashboardRequest(
            active,
            request,
            allowCloudflareRefresh: false,
          );
        }
      }
      rethrow;
    } on PterodactylApiException catch (error) {
      if (error.isUnauthenticatedSession) {
        _goToLoginFor(active);
      }
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = _snapshot;
    final colors = ShadTheme.of(context).colorScheme;

    return Scaffold(
      body: ColoredBox(
        color: colors.background,
        child: SafeArea(child: _buildBody(data)),
      ),
    );
  }

  Widget _buildBody(DashboardSnapshot? data) {
    if (_loading && data == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final error = _loadError;
    if (error != null && data == null) {
      return DashboardError(
        error: error,
        onRetry: _reload,
        onLogin: () => context.go('/login'),
      );
    }

    if (data == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: <Widget>[
        Expanded(
          child: RefreshIndicator(
            onRefresh: _reload,
            child: DashboardTabView(
              snapshot: data,
              selectedTab: _selectedTab,
              onSelectTab: _selectTab,
              onOpenServer: _openServer,
              onLogout: _logout,
            ),
          ),
        ),
        DashboardNavigation(
          selectedIndex: _selectedTab,
          onDestinationSelected: _selectTab,
        ),
      ],
    );
  }

  void _selectTab(int index) {
    if (_selectedTab == index) return;
    setState(() => _selectedTab = index);
    _syncStatsRefreshTimer();
  }

  void _syncStatsRefreshTimer() {
    if (!_shouldPollStats) {
      _cancelStatsRefreshTimer();
      return;
    }

    _statsRefreshTimer ??= Timer.periodic(
      _statsRefreshInterval,
      (_) => unawaited(_refreshStats()),
    );
  }

  bool get _shouldPollStats {
    return _appInForeground &&
        _snapshot != null &&
        (_selectedTab == 0 || _selectedTab == 1);
  }

  void _cancelStatsRefreshTimer() {
    _statsRefreshTimer?.cancel();
    _statsRefreshTimer = null;
  }

  Future<void> _refreshStats() async {
    if (_statsRefreshInFlight || !_shouldPollStats) return;

    final current = _snapshot;
    if (current == null) return;

    _statsRefreshInFlight = true;
    try {
      final refreshed = await _refreshDashboardStats(current);
      if (!mounted || !identical(_snapshot, current)) return;

      setState(() {
        _snapshot = refreshed;
        _loadError = null;
      });
    } on Object {
      // Keep the last useful snapshot visible. Authentication failures already
      // trigger navigation from _runDashboardRequest.
    } finally {
      _statsRefreshInFlight = false;
    }
  }

  Future<void> _logout() async {
    _cancelStatsRefreshTimer();
    final active = await ref.read(activeAccountProvider.future);
    if (active == null) {
      if (mounted) context.go('/login');
      return;
    }

    await ref.read(authSessionServiceProvider).logout(active);
    ref.invalidate(activeAccountProvider);
    if (mounted) context.go('/login');
  }

  void _openServer(DashboardServer server) {
    context.push(
      '/servers/${Uri.encodeComponent(server.server.identifier)}',
      extra: server,
    );
  }

  Future<bool> _refreshCloudflareAccess(ActiveAccount active) async {
    if (_cloudflareAccessInProgress || !mounted) return false;

    _cloudflareAccessInProgress = true;
    try {
      final launcher = widget.cloudflareAccessLauncher ?? _openCloudflareAccess;
      final completed = await launcher(context, active.baseUri);
      if (!mounted || !completed) return false;

      await ref
          .read(authSessionServiceProvider)
          .importCloudflareCookies(
            profileId: active.profileId,
            baseUri: active.baseUri,
          );
      return true;
    } finally {
      _cloudflareAccessInProgress = false;
    }
  }

  void _goToLoginFor(ActiveAccount active) {
    if (!mounted) return;
    context.go(
      '/login',
      extra: LoginPrefill(
        baseUrl: active.panel.baseUrl,
        username: active.account.email.isNotEmpty
            ? active.account.email
            : active.account.username,
        profileId: active.profileId,
      ),
    );
  }
}

Future<bool> _openCloudflareAccess(BuildContext context, Uri baseUri) async {
  final completed = await Navigator.of(context).push<bool>(
    MaterialPageRoute<bool>(
      builder: (_) => CloudflareAccessScreen(baseUri: baseUri),
    ),
  );
  return completed == true;
}
