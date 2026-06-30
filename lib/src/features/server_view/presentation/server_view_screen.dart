import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pterodactyl_mobile/src/core/di/providers.dart';
import 'package:pterodactyl_mobile/src/core/errors/app_exception.dart';
import 'package:pterodactyl_mobile/src/features/auth/presentation/cloudflare_access_screen.dart';
import 'package:pterodactyl_mobile/src/features/auth/presentation/login_screen.dart';
import 'package:pterodactyl_mobile/src/features/components/custom/empty_state.dart';
import 'package:pterodactyl_mobile/src/features/components/navigation/server_view/server_view_shell.dart';
import 'package:pterodactyl_mobile/src/features/components/navigation/server_view/tabs/server_console.dart';
import 'package:pterodactyl_mobile/src/features/components/navigation/server_view/tabs/server_file_manager.dart';
import 'package:pterodactyl_mobile/src/features/components/navigation/server_view/tabs/server_settings.dart';
import 'package:pterodactyl_mobile/src/features/components/navigation/server_view/tabs/server_stats.dart';
import 'package:pterodactyl_mobile/src/features/credentials/models/active_account.dart';
import 'package:pterodactyl_mobile/src/features/server_view/models/console_line.dart';
import 'package:pterodactyl_mobile/src/features/server_view/models/server_runtime_sample.dart';
import 'package:pterodactyl_mobile/src/features/server_view/models/server_view_models.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/api/realtime_service.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/models/dashboard_server.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/models/server_stats.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

typedef ServerCloudflareAccessLauncher =
    Future<bool> Function(BuildContext context, Uri baseUri);

class ServerViewScreen extends ConsumerStatefulWidget {
  const ServerViewScreen({
    super.key,
    required this.serverId,
    this.initialServer,
    this.cloudflareAccessLauncher,
    this.connectRealtime = true,
    this.refreshOnInit = true,
  });

  final String serverId;
  final DashboardServer? initialServer;
  final ServerCloudflareAccessLauncher? cloudflareAccessLauncher;
  final bool connectRealtime;
  final bool refreshOnInit;

  @override
  ConsumerState<ServerViewScreen> createState() => _ServerViewScreenState();
}

class _ServerViewScreenState extends ConsumerState<ServerViewScreen> {
  final _consoleBuffer = ConsoleLogBuffer();
  final _sampleBuffer = RuntimeSampleBuffer();

  DashboardServer? _server;
  ServerStats? _latestStats;
  ActiveAccount? _active;
  ServerViewTab _selectedTab = ServerViewTab.console;
  PterodactylRealtimeService? _realtime;
  StreamSubscription<WingsEvent>? _realtimeSubscription;
  Object? _loadError;
  bool _loading = false;
  bool _connected = false;
  bool _cloudflareAccessInProgress = false;

  @override
  void initState() {
    super.initState();
    _server = widget.initialServer;
    _latestStats = widget.initialServer?.stats;
    _seedInitialSample(widget.initialServer?.stats);
    if (widget.refreshOnInit) unawaited(_reload());
  }

  @override
  void dispose() {
    unawaited(_realtimeSubscription?.cancel() ?? Future<void>.value());
    unawaited(_realtime?.dispose() ?? Future<void>.value());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    final server = _effectiveServer;

    return Scaffold(
      body: ColoredBox(
        color: colors.background,
        child: SafeArea(
          child: server == null
              ? _buildEmptyBody()
              : ServerViewShell(
                  serverName: server.server.name,
                  selectedTab: _selectedTab,
                  onBack: _goBack,
                  onTabSelected: (tab) => setState(() => _selectedTab = tab),
                  child: _buildTab(server),
                ),
        ),
      ),
    );
  }

  Widget _buildEmptyBody() {
    if (_loading) return const Center(child: CircularProgressIndicator());

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: AppEmptyState(
          icon: Icons.dns_outlined,
          title: 'No se pudo cargar el servidor',
          message: _loadError?.toString() ?? 'Servidor no disponible.',
          action: ShadButton.outline(
            onPressed: _reload,
            child: const Text('Reintentar'),
          ),
        ),
      ),
    );
  }

  Widget _buildTab(DashboardServer server) {
    final service = ref.watch(serverViewServiceProvider);
    final stats = _latestStats ?? server.stats;

    return switch (_selectedTab) {
      ServerViewTab.console => ServerConsoleTab(
        server: server,
        stats: stats,
        connected: _connected,
        lines: _consoleBuffer.lines,
        onCommand: _sendCommand,
        onPowerSignal: _sendPowerSignal,
      ),
      ServerViewTab.stats => ServerStatsTab(
        server: server,
        stats: stats,
        samples: _sampleBuffer.samples,
      ),
      ServerViewTab.files => ServerFileManagerTab(
        serverIdentifier: widget.serverId,
        service: service,
        runTask: <T>(action) => _runPanelTask<T>(action),
      ),
      ServerViewTab.settings => const ServerSettingsTab(),
    };
  }

  DashboardServer? get _effectiveServer {
    final server = _server;
    final stats = _latestStats;
    if (server == null || stats == null) return server;
    return DashboardServer(
      server: server.server,
      stats: stats,
      statsError: server.statsError,
    );
  }

  Future<void> _reload() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });

    try {
      final active = await _ensureActiveAccount();
      _active = active;
      if (widget.connectRealtime) unawaited(_connectRealtime(active));

      final server = await _runPanelTask(
        (active) => ref
            .read(serverViewServiceProvider)
            .loadServer(active, widget.serverId),
      );
      if (!mounted) return;
      setState(() {
        _server = server;
        _latestStats = server.stats;
        _loadError = null;
      });
      _seedInitialSample(server.stats);
    } on Object catch (error) {
      if (mounted) setState(() => _loadError = error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<ActiveAccount> _ensureActiveAccount() async {
    final active = await ref.read(activeAccountProvider.future);
    if (active == null) {
      if (mounted) context.go('/login');
      throw const AppException(
        'No hay una cuenta activa.',
        layer: FailureLayer.validation,
      );
    }
    return active;
  }

  Future<T> _runPanelTask<T>(
    Future<T> Function(ActiveAccount active) action, {
    bool allowCloudflareRefresh = true,
  }) async {
    final active = _active ?? await _ensureActiveAccount();

    try {
      return await action(active);
    } on CloudflareAccessException catch (error) {
      if (error.state == CloudflareAccessState.accessLoginRequired &&
          allowCloudflareRefresh) {
        final refreshed = await _refreshCloudflareAccess(active);
        if (refreshed) {
          return _runPanelTask(action, allowCloudflareRefresh: false);
        }
      }
      rethrow;
    } on PterodactylApiException catch (error) {
      if (error.isUnauthenticatedSession) _goToLoginFor(active);
      rethrow;
    }
  }

  Future<void> _connectRealtime(ActiveAccount active) async {
    await _realtimeSubscription?.cancel();
    await _realtime?.dispose();

    final service = ref.read(serverViewServiceProvider);
    final realtime = service.realtimeFor(active);
    _realtime = realtime;
    _realtimeSubscription = realtime.events.listen(_handleRealtimeEvent);

    try {
      await realtime.connect(widget.serverId);
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _connected = false;
        });
        _appendConsoleLine(
          ConsoleLine.parseAnsi(
            'No se pudo conectar el WebSocket: $error',
            source: ConsoleLineSource.error,
          ),
        );
      }
    }
  }

  void _handleRealtimeEvent(WingsEvent event) {
    if (!mounted) return;

    switch (event.event) {
      case 'auth success':
        setState(() {
          _connected = true;
        });
        _realtime?.send('send logs');
        _realtime?.send('send stats');
      case 'SOCKET_CLOSE':
        setState(() => _connected = false);
      case 'SOCKET_ERROR':
        setState(() {
          _connected = false;
        });
        _appendConsoleText(event.args, ConsoleLineSource.error);
      case 'stats':
        _handleStatsEvent(event.args);
      case 'console output':
      case 'install output':
      case 'transfer logs':
        _appendConsoleText(event.args, ConsoleLineSource.console);
      case 'daemon message':
        _appendConsoleText(event.args, ConsoleLineSource.daemon);
      case 'daemon error':
        _appendConsoleText(event.args, ConsoleLineSource.error);
      default:
        if (event.event == 'status' && event.args.isNotEmpty) {
          _appendConsoleText(<Object?>[
            '[status] ${event.args.first}',
          ], ConsoleLineSource.daemon);
        }
    }
  }

  void _handleStatsEvent(List<Object?> args) {
    if (args.isEmpty) return;

    try {
      final sample = ServerRuntimeSample.fromStatsPayload(
        args.first,
        previous: _sampleBuffer.last,
      );
      _sampleBuffer.add(sample);
      final stats = ServerStats(
        currentState: sample.state,
        isSuspended: false,
        resources: sample.resources,
      );
      setState(() {
        _latestStats = stats;
      });
    } on Object catch (error) {
      _appendConsoleLine(
        ConsoleLine.parseAnsi(
          'No se pudo parsear stats realtime: $error',
          source: ConsoleLineSource.error,
        ),
      );
    }
  }

  void _appendConsoleText(List<Object?> args, ConsoleLineSource source) {
    if (args.isEmpty) return;
    final text = args.first?.toString() ?? '';
    if (text.isEmpty) return;
    _appendConsoleLine(
      ConsoleLine.parseAnsi(_ensureConsoleTerminator(text), source: source),
    );
  }

  String _ensureConsoleTerminator(String text) {
    if (text.endsWith('\n') || text.endsWith('\r')) return text;
    return '$text\r\n';
  }

  void _appendConsoleLine(ConsoleLine line) {
    setState(() {
      _consoleBuffer.add(line);
    });
  }

  Future<bool> _sendCommand(String command) async {
    try {
      _realtime?.send('send command', command);
      return true;
    } on Object catch (error) {
      _appendConsoleLine(
        ConsoleLine.parseAnsi(
          'No se pudo enviar el comando: $error',
          source: ConsoleLineSource.error,
        ),
      );
      return false;
    }
  }

  Future<void> _sendPowerSignal(ServerPowerSignal signal) async {
    try {
      final realtime = _realtime;
      if (_connected && realtime != null) {
        realtime.send('set state', signal.value);
        return;
      }

      await _runPanelTask(
        (active) => ref
            .read(serverViewServiceProvider)
            .sendPowerSignal(active, widget.serverId, signal.value),
      );
    } on Object catch (error) {
      _appendConsoleLine(
        ConsoleLine.parseAnsi(
          'No se pudo enviar la senal ${signal.value}: $error',
          source: ConsoleLineSource.error,
        ),
      );
    }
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

  void _goBack() {
    if (context.canPop()) {
      context.pop();
      return;
    }
    context.go('/dashboard');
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

  void _seedInitialSample(ServerStats? stats) {
    if (stats == null || _sampleBuffer.samples.isNotEmpty) return;
    _sampleBuffer.add(
      ServerRuntimeSample(
        timestamp: DateTime.now(),
        state: stats.currentState,
        resources: stats.resources,
        networkRxRateBytes: 0,
        networkTxRateBytes: 0,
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
