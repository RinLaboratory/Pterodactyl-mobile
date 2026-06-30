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

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  Future<DashboardSnapshot>? _snapshot;
  int _selectedTab = 0;
  bool _cloudflareAccessInProgress = false;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final active = await ref.read(activeAccountProvider.future);
    if (!mounted) return;
    if (active == null) {
      context.go('/login');
      return;
    }

    setState(() {
      _snapshot = _loadDashboard(active);
    });
  }

  Future<DashboardSnapshot> _loadDashboard(
    ActiveAccount active, {
    bool allowCloudflareRefresh = true,
  }) async {
    try {
      return await ref.read(dashboardServiceProvider).load(active);
    } on CloudflareAccessException catch (error) {
      if (error.state == CloudflareAccessState.accessLoginRequired &&
          allowCloudflareRefresh) {
        final refreshed = await _refreshCloudflareAccess(active);
        if (refreshed) {
          return _loadDashboard(active, allowCloudflareRefresh: false);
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
    final future = _snapshot;
    final colors = ShadTheme.of(context).colorScheme;

    return Scaffold(
      body: ColoredBox(
        color: colors.background,
        child: SafeArea(
          child: FutureBuilder<DashboardSnapshot>(
            future: future,
            builder: (context, snapshot) {
              if (future == null ||
                  snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return DashboardError(
                  error: snapshot.error!,
                  onRetry: _reload,
                  onLogin: () => context.go('/login'),
                );
              }

              final data = snapshot.requireData;
              return Column(
                children: <Widget>[
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: _reload,
                      child: DashboardTabView(
                        snapshot: data,
                        selectedTab: _selectedTab,
                        onSelectTab: (index) {
                          setState(() => _selectedTab = index);
                        },
                        onOpenServer: _openServer,
                        onLogout: _logout,
                      ),
                    ),
                  ),
                  DashboardNavigation(
                    selectedIndex: _selectedTab,
                    onDestinationSelected: (index) {
                      setState(() => _selectedTab = index);
                    },
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _logout() async {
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
