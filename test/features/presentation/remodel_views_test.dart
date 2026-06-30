import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pterodactyl_mobile/src/core/di/providers.dart';
import 'package:pterodactyl_mobile/src/core/errors/app_exception.dart';
import 'package:pterodactyl_mobile/src/core/theme/app_theme.dart';
import 'package:pterodactyl_mobile/src/features/auth/models/auth_models.dart';
import 'package:pterodactyl_mobile/src/features/auth/presentation/login_screen.dart';
import 'package:pterodactyl_mobile/src/features/auth/presentation/recaptcha_challenge_screen.dart';
import 'package:pterodactyl_mobile/src/features/auth/services/auth_session_service.dart';
import 'package:pterodactyl_mobile/src/features/components/custom/account_manager/screen.dart';
import 'package:pterodactyl_mobile/src/features/components/navigation/server_view/tabs/server_file_manager.dart';
import 'package:pterodactyl_mobile/src/features/credentials/credential_manager.dart';
import 'package:pterodactyl_mobile/src/features/credentials/models/account_profile.dart';
import 'package:pterodactyl_mobile/src/features/credentials/models/active_account.dart';
import 'package:pterodactyl_mobile/src/features/credentials/models/credential_vault.dart';
import 'package:pterodactyl_mobile/src/features/credentials/models/panel_profile.dart';
import 'package:pterodactyl_mobile/src/features/dashboard/dashboard_service.dart';
import 'package:pterodactyl_mobile/src/features/dashboard/presentation/dashboard_screen.dart';
import 'package:pterodactyl_mobile/src/features/server_view/presentation/server_view_screen.dart';
import 'package:pterodactyl_mobile/src/features/server_view/server_view_service.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/models/client_account.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/models/client_server.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/models/dashboard_server.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/models/resource_usage.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/models/server_allocation.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/models/server_file_object.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/models/server_limit.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/models/server_stats.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  testWidgets('login renders in light and dark themes', (tester) async {
    final vault = CredentialVault.empty();
    await tester.pumpWidget(_app(LoginScreen(), vault: vault));
    expect(find.text('Iniciar sesion'), findsWidgets);
    expect(find.text('Gestor de cuentas'), findsOneWidget);
    expect(find.text('Cuentas guardadas'), findsNothing);

    await tester.pumpWidget(
      _app(LoginScreen(), vault: vault, themeMode: ThemeMode.dark),
    );
    expect(find.text('Pterodactyl'), findsOneWidget);
  });

  testWidgets('2FA uses six digit OTP before recovery token mode', (
    tester,
  ) async {
    final auth = _FakeAuthSessionService();
    await tester.pumpWidget(
      _app(
        const LoginScreen(
          prefill: LoginPrefill(
            baseUrl: 'https://panel.example.com',
            username: 'rin@example.com',
          ),
        ),
        vault: CredentialVault.empty(),
        auth: auth,
      ),
    );

    await tester.enterText(_editableTextByKey('login-password'), 'secret');
    await tester.pump();
    expect(_buttonWithLabel(tester, 'Iniciar sesion').onPressed, isNotNull);
    await tester.tap(_buttonFinder('Iniciar sesion'));
    await tester.pumpAndSettle();

    expect(find.byType(ShadInputOTP), findsOneWidget);
    expect(find.byType(ShadInputOTPSlot), findsNWidgets(6));
    expect(_verifyButton(tester).onPressed, isNull);

    await tester.enterText(find.byType(EditableText).first, '12a345');
    await tester.pump();
    expect(_verifyButton(tester).onPressed, isNull);

    await tester.enterText(find.byType(EditableText).first, '123456');
    await tester.pump();
    expect(_verifyButton(tester).onPressed, isNotNull);

    await tester.tap(find.text('Usar recovery token'));
    await tester.pumpAndSettle();
    expect(find.byType(ShadInputOTP), findsNothing);
    expect(find.text('Recovery token'), findsOneWidget);
  });

  testWidgets('account manager shows saved accounts and active badge', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(const AccountManagerScreen(), vault: _vaultWithAccount()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Account manager'), findsOneWidget);
    expect(find.text('Jhon Doe'), findsOneWidget);
    expect(find.text('Activo'), findsOneWidget);
    expect(find.text('Switch account'), findsOneWidget);
  });

  testWidgets('dashboard shell exposes notifications empty tab', (
    tester,
  ) async {
    final active = _activeAccount();
    await tester.pumpWidget(
      _app(
        const DashboardScreen(),
        vault: _vaultWithAccount(),
        active: active,
        dashboard: _FakeDashboardService(
          DashboardSnapshot(
            activeAccount: active,
            servers: <DashboardServer>[_dashboardServer()],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Server List'), findsOneWidget);
    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Account'), findsOneWidget);
    expect(find.text('Hello Jhon Doe'), findsOneWidget);
    expect(find.text('panel.example.com'), findsNothing);
    expect(find.text('Last incident'), findsOneWidget);
    expect(find.text('No hay incidentes recientes.'), findsOneWidget);

    await tester.tap(find.text('Server List'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.chevron_right), findsOneWidget);

    await tester.tap(find.text('Notifications'));
    await tester.pumpAndSettle();
    expect(find.text('Sin notificaciones'), findsOneWidget);
  });

  testWidgets('dashboard polls stats on home and updates snapshot', (
    tester,
  ) async {
    final active = _activeAccount();
    final dashboard = _FakeDashboardService(
      DashboardSnapshot(
        activeAccount: active,
        servers: <DashboardServer>[_dashboardServer()],
      ),
      refreshResults: <Object>[
        DashboardSnapshot(
          activeAccount: active,
          servers: <DashboardServer>[_dashboardServer(cpuAbsolute: 75)],
        ),
      ],
    );

    await tester.pumpWidget(
      _app(
        const DashboardScreen(),
        vault: _vaultWithAccount(),
        active: active,
        dashboard: dashboard,
      ),
    );
    await tester.pumpAndSettle();

    expect(dashboard.refreshStatsCount, 0);
    expect(find.text('25%'), findsWidgets);

    await tester.pump(const Duration(seconds: 5));
    await tester.pump();

    expect(dashboard.refreshStatsCount, 1);
    expect(find.text('75%'), findsWidgets);
  });

  testWidgets('dashboard polls stats on server list tab', (tester) async {
    final active = _activeAccount();
    final dashboard = _FakeDashboardService(
      DashboardSnapshot(
        activeAccount: active,
        servers: <DashboardServer>[_dashboardServer()],
      ),
      refreshResults: <Object>[
        DashboardSnapshot(
          activeAccount: active,
          servers: <DashboardServer>[_dashboardServer(cpuAbsolute: 60)],
        ),
      ],
    );

    await tester.pumpWidget(
      _app(
        const DashboardScreen(),
        vault: _vaultWithAccount(),
        active: active,
        dashboard: dashboard,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Server List'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();

    expect(dashboard.refreshStatsCount, 1);
    expect(find.text('60%'), findsOneWidget);
  });

  testWidgets('dashboard pauses stats polling on notifications tab', (
    tester,
  ) async {
    final active = _activeAccount();
    final dashboard = _FakeDashboardService(
      DashboardSnapshot(
        activeAccount: active,
        servers: <DashboardServer>[_dashboardServer()],
      ),
    );

    await tester.pumpWidget(
      _app(
        const DashboardScreen(),
        vault: _vaultWithAccount(),
        active: active,
        dashboard: dashboard,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Notifications'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 15));
    await tester.pump();

    expect(dashboard.refreshStatsCount, 0);
  });

  testWidgets('dashboard skips overlapping stats refreshes', (tester) async {
    final active = _activeAccount();
    final refreshCompleter = Completer<DashboardSnapshot>();
    final dashboard = _FakeDashboardService(
      DashboardSnapshot(
        activeAccount: active,
        servers: <DashboardServer>[_dashboardServer()],
      ),
      refreshCompleter: refreshCompleter,
    );

    await tester.pumpWidget(
      _app(
        const DashboardScreen(),
        vault: _vaultWithAccount(),
        active: active,
        dashboard: dashboard,
      ),
    );
    await tester.pumpAndSettle();

    await tester.pump(const Duration(seconds: 5));
    await tester.pump();

    expect(dashboard.refreshStatsCount, 1);
    expect(dashboard.refreshStatsInFlight, 1);

    await tester.pump(const Duration(seconds: 5));
    await tester.pump();

    expect(dashboard.refreshStatsCount, 1);
    expect(dashboard.maxConcurrentRefreshStats, 1);

    refreshCompleter.complete(
      DashboardSnapshot(
        activeAccount: active,
        servers: <DashboardServer>[_dashboardServer(cpuAbsolute: 40)],
      ),
    );
    await tester.pump();

    expect(dashboard.refreshStatsInFlight, 0);
    expect(find.text('40%'), findsWidgets);
  });

  testWidgets('dashboard server cards navigate to server view', (tester) async {
    final active = _activeAccount();
    await tester.pumpWidget(
      _routerApp(
        initialLocation: '/dashboard',
        vault: _vaultWithAccount(),
        active: active,
        includeServerRoute: true,
        dashboard: _FakeDashboardService(
          DashboardSnapshot(
            activeAccount: active,
            servers: <DashboardServer>[_dashboardServer()],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Proxy 1').first);
    await tester.pumpAndSettle();

    expect(find.byType(ServerViewScreen), findsOneWidget);
    expect(find.text('Console'), findsWidgets);
    expect(find.text('Proxy 1'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    expect(find.text('Hello Jhon Doe'), findsOneWidget);
  });

  testWidgets('server view tabs switch inside the server shell', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        ServerViewScreen(
          serverId: 'server-1',
          initialServer: _dashboardServer(),
          connectRealtime: false,
          refreshOnInit: false,
        ),
        vault: _vaultWithAccount(),
        active: _activeAccount(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Type a command...'), findsOneWidget);

    await tester.tap(find.text('Stats'));
    await tester.pumpAndSettle();
    expect(find.text('Memory'), findsWidgets);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Databases'), findsOneWidget);
    expect(find.text('Activity logs'), findsOneWidget);
  });

  testWidgets('server file manager exposes global and item menus', (
    tester,
  ) async {
    final active = _activeAccount();
    final service = _FakeServerViewService(<ServerFileObject>[
      ServerFileObject.fromJson(<String, Object?>{
        'name': 'logs',
        'is_file': false,
      }),
      ServerFileObject.fromJson(<String, Object?>{
        'name': 'backup.zip',
        'is_file': true,
        'size': 2048,
      }),
    ]);

    await tester.pumpWidget(
      _app(
        ServerFileManagerTab(
          serverIdentifier: 'server-1',
          service: service,
          runTask: <T>(action) => action(active),
        ),
        vault: _vaultWithAccount(),
        active: active,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('home'), findsOneWidget);
    expect(find.text('logs'), findsOneWidget);
    expect(find.text('backup.zip'), findsOneWidget);

    await tester.tap(find.byTooltip('File actions'));
    await tester.pumpAndSettle();
    expect(find.text('Nueva carpeta'), findsOneWidget);
    expect(find.text('Nuevo archivo'), findsOneWidget);
    expect(find.text('Subir archivo'), findsOneWidget);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('File options').last);
    await tester.pumpAndSettle();
    expect(find.text('Renombrar'), findsOneWidget);
    expect(find.text('Mover'), findsOneWidget);
    expect(find.text('Archivar'), findsOneWidget);
    expect(find.text('Descomprimir'), findsOneWidget);
    expect(find.text('Eliminar'), findsOneWidget);
  });

  testWidgets('account manager back returns to authenticated account tab', (
    tester,
  ) async {
    final active = _activeAccount();
    await tester.pumpWidget(
      _routerApp(
        initialLocation: '/dashboard',
        vault: _vaultWithAccount(),
        active: active,
        dashboard: _FakeDashboardService(
          DashboardSnapshot(
            activeAccount: active,
            servers: <DashboardServer>[_dashboardServer()],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    await tester.tap(_buttonFinder('Account manager'));
    await tester.pumpAndSettle();
    expect(find.text('Switch account'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsNothing);
    expect(find.text('Switch account'), findsNothing);
    expect(find.text('Jhon Doe'), findsOneWidget);
    expect(find.text('jhon@example.com'), findsOneWidget);
  });

  testWidgets(
    'dashboard unauthenticated session redirects to prefilled login',
    (tester) async {
      await tester.pumpWidget(
        _routerApp(
          initialLocation: '/dashboard',
          vault: _vaultWithAccount(),
          dashboard: _FakeDashboardService.error(
            _unauthenticatedSessionError(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(
        _inputText(tester, 'login-panel-url'),
        'https://panel.example.com',
      );
      expect(_inputText(tester, 'login-username'), 'jhon@example.com');
      expect(_inputText(tester, 'login-password'), isEmpty);
      expect(find.text('No se pudo cargar el dashboard'), findsNothing);
    },
  );

  testWidgets('dashboard resolves Cloudflare access and retries load', (
    tester,
  ) async {
    final active = _activeAccount();
    final auth = _FakeAuthSessionService();
    final dashboard = _FakeDashboardService.sequence(<Object>[
      _cloudflareLoginRequiredError(),
      DashboardSnapshot(
        activeAccount: active,
        servers: <DashboardServer>[_dashboardServer()],
      ),
    ]);
    var launcherCalls = 0;
    Uri? launchedUri;

    await tester.pumpWidget(
      _app(
        DashboardScreen(
          cloudflareAccessLauncher: (context, baseUri) async {
            launcherCalls++;
            launchedUri = baseUri;
            return true;
          },
        ),
        vault: _vaultWithAccount(),
        active: active,
        auth: auth,
        dashboard: dashboard,
      ),
    );
    await tester.pumpAndSettle();

    expect(launcherCalls, 1);
    expect(launchedUri, active.baseUri);
    expect(auth.importCloudflareCookiesCount, 1);
    expect(auth.importedCloudflareProfileId, 'account-1');
    expect(auth.importedCloudflareBaseUri, active.baseUri);
    expect(dashboard.loadCount, 2);
    expect(find.text('No se pudo cargar el dashboard'), findsNothing);
    expect(find.text('Hello Jhon Doe'), findsOneWidget);
  });

  testWidgets('dashboard shows Cloudflare error when access is cancelled', (
    tester,
  ) async {
    final active = _activeAccount();
    final auth = _FakeAuthSessionService();
    final dashboard = _FakeDashboardService.error(
      _cloudflareLoginRequiredError(),
    );
    var launcherCalls = 0;

    await tester.pumpWidget(
      _app(
        DashboardScreen(
          cloudflareAccessLauncher: (context, baseUri) async {
            launcherCalls++;
            return false;
          },
        ),
        vault: _vaultWithAccount(),
        active: active,
        auth: auth,
        dashboard: dashboard,
      ),
    );
    await tester.pumpAndSettle();

    expect(launcherCalls, 1);
    expect(auth.importCloudflareCookiesCount, 0);
    expect(dashboard.loadCount, 1);
    expect(find.text('No se pudo cargar el dashboard'), findsOneWidget);
    expect(
      find.text('Cloudflare Access requiere autenticacion.'),
      findsOneWidget,
    );
  });

  testWidgets('update credentials reuses account profile for login', (
    tester,
  ) async {
    final auth = _FakeAuthSessionService();
    await tester.pumpWidget(
      _routerApp(
        initialLocation: '/accounts',
        vault: _vaultWithAccount(),
        auth: auth,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Opciones'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Actualizar credenciales'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(_inputText(tester, 'login-panel-url'), 'https://panel.example.com');
    expect(_inputText(tester, 'login-username'), 'jhon@example.com');
    expect(_inputText(tester, 'login-password'), isEmpty);

    await tester.enterText(_editableTextByKey('login-password'), 'new-secret');
    await tester.pump();
    await tester.tap(_buttonFinder('Iniciar sesion'));
    await tester.pumpAndSettle();

    expect(auth.submittedBaseUrl, 'https://panel.example.com');
    expect(auth.submittedUsername, 'jhon@example.com');
    expect(auth.submittedPassword, 'new-secret');
    expect(auth.submittedProfileId, 'account-1');
  });

  testWidgets('prefilled login still opens recaptcha challenge', (
    tester,
  ) async {
    final auth = _FakeAuthSessionService(
      loginOutcome: LoginNeedsRecaptcha(
        baseUri: Uri.parse('https://panel.example.com'),
        profileId: 'account-1',
        siteKey: 'site-key',
      ),
    );
    await tester.pumpWidget(
      _app(
        const LoginScreen(
          prefill: LoginPrefill(
            baseUrl: 'https://panel.example.com',
            username: 'jhon@example.com',
            profileId: 'account-1',
          ),
        ),
        vault: _vaultWithAccount(),
        auth: auth,
      ),
    );

    await tester.enterText(_editableTextByKey('login-password'), 'new-secret');
    await tester.pump();
    await tester.tap(_buttonFinder('Iniciar sesion'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(auth.submittedProfileId, 'account-1');
    expect(find.byType(RecaptchaChallengeScreen), findsOneWidget);
  });
}

ShadButton _verifyButton(WidgetTester tester) {
  return _buttonWithLabel(tester, 'Verificar 2FA');
}

ShadButton _buttonWithLabel(WidgetTester tester, String label) {
  return tester.widget<ShadButton>(_buttonFinder(label));
}

Finder _buttonFinder(String label) {
  return find.ancestor(of: find.text(label), matching: find.byType(ShadButton));
}

Finder _editableTextByKey(String key) {
  return find.descendant(
    of: find.byKey(Key(key)),
    matching: find.byType(EditableText),
  );
}

String _inputText(WidgetTester tester, String key) {
  final editable = tester.widget<EditableText>(_editableTextByKey(key));
  return editable.controller.text;
}

Widget _app(
  Widget child, {
  required CredentialVault vault,
  ThemeMode themeMode = ThemeMode.light,
  AuthSessionService? auth,
  ActiveAccount? active,
  DashboardService? dashboard,
  ServerViewService? serverView,
}) {
  return ProviderScope(
    overrides: [
      credentialManagerProvider.overrideWithValue(
        _FakeCredentialManager(vault),
      ),
      authSessionServiceProvider.overrideWithValue(
        auth ?? _FakeAuthSessionService(),
      ),
      if (active != null)
        activeAccountProvider.overrideWith((ref) async => active),
      if (dashboard != null)
        dashboardServiceProvider.overrideWithValue(dashboard),
      if (serverView != null)
        serverViewServiceProvider.overrideWithValue(serverView),
    ],
    child: ShadApp(
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      home: child,
    ),
  );
}

Widget _routerApp({
  required String initialLocation,
  required CredentialVault vault,
  ThemeMode themeMode = ThemeMode.light,
  AuthSessionService? auth,
  ActiveAccount? active,
  DashboardService? dashboard,
  CloudflareAccessLauncher? cloudflareAccessLauncher,
  bool includeServerRoute = false,
}) {
  final router = GoRouter(
    initialLocation: initialLocation,
    routes: <RouteBase>[
      GoRoute(
        path: '/accounts',
        builder: (context, state) => const AccountManagerScreen(),
      ),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => cloudflareAccessLauncher == null
            ? const DashboardScreen()
            : DashboardScreen(
                cloudflareAccessLauncher: cloudflareAccessLauncher,
              ),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) =>
            LoginScreen(prefill: _loginPrefillFromState(state)),
      ),
      if (includeServerRoute)
        GoRoute(
          path: '/servers/:serverId',
          builder: (context, state) {
            final extra = state.extra;
            return ServerViewScreen(
              serverId: state.pathParameters['serverId'] ?? '',
              initialServer: extra is DashboardServer ? extra : null,
              connectRealtime: false,
              refreshOnInit: false,
            );
          },
        ),
    ],
  );

  return ProviderScope(
    overrides: [
      credentialManagerProvider.overrideWithValue(
        _FakeCredentialManager(vault),
      ),
      authSessionServiceProvider.overrideWithValue(
        auth ?? _FakeAuthSessionService(),
      ),
      if (active != null)
        activeAccountProvider.overrideWith((ref) async => active),
      if (dashboard != null)
        dashboardServiceProvider.overrideWithValue(dashboard),
    ],
    child: ShadApp.router(
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      routerConfig: router,
    ),
  );
}

LoginPrefill _loginPrefillFromState(GoRouterState state) {
  final extra = state.extra;
  if (extra is LoginPrefill) return extra;
  return LoginPrefill(
    baseUrl: state.uri.queryParameters['panel'],
    username: state.uri.queryParameters['user'],
  );
}

CredentialVault _vaultWithAccount() {
  final panel = PanelProfile(
    id: 'panel-1',
    baseUrl: 'https://panel.example.com',
    displayName: 'panel.example.com',
    createdAt: DateTime.utc(2026),
    updatedAt: DateTime.utc(2026),
  );
  final account = AccountProfile(
    id: 'account-1',
    panelId: panel.id,
    userId: 1,
    username: 'jhon',
    email: 'jhon@example.com',
    displayName: 'Jhon Doe',
    isAdmin: false,
    createdAt: DateTime.utc(2026),
    lastAuthenticatedAt: DateTime.utc(2026),
  );

  return CredentialVault(
    panels: <PanelProfile>[panel],
    accounts: <AccountProfile>[account],
    activeAccountId: account.id,
  );
}

ActiveAccount _activeAccount() {
  final vault = _vaultWithAccount();
  return vault.active!;
}

DashboardServer _dashboardServer({
  double cpuAbsolute = 25,
  int memoryBytes = 256 * 1024 * 1024,
  int diskBytes = 512 * 1024 * 1024,
  int uptime = 60000,
}) {
  return DashboardServer(
    server: const ClientServer(
      identifier: 'server-1',
      uuid: 'server-1-uuid',
      name: 'Proxy 1',
      node: 'node-a',
      description: '',
      status: 'running',
      serverOwner: true,
      isNodeUnderMaintenance: false,
      isTransferring: false,
      limits: ServerLimits(
        memoryMb: 1024,
        swapMb: 0,
        diskMb: 2048,
        ioWeight: 500,
        cpuPercent: 100,
        oomDisabled: false,
      ),
      allocations: <ServerAllocation>[],
    ),
    stats: ServerStats(
      currentState: 'running',
      isSuspended: false,
      resources: ResourceUsage(
        memoryBytes: memoryBytes,
        cpuAbsolute: cpuAbsolute,
        diskBytes: diskBytes,
        networkRxBytes: 0,
        networkTxBytes: 0,
        uptime: uptime,
      ),
    ),
  );
}

PterodactylApiException _unauthenticatedSessionError() {
  return const PterodactylApiException(
    message: 'Unauthenticated.',
    statusCode: 401,
    errors: <PterodactylApiError>[
      PterodactylApiError(
        code: 'AuthenticationException',
        detail: 'Unauthenticated.',
      ),
    ],
  );
}

CloudflareAccessException _cloudflareLoginRequiredError() {
  return const CloudflareAccessException(
    'Cloudflare Access requiere autenticacion.',
    state: CloudflareAccessState.accessLoginRequired,
  );
}

class _FakeCredentialManager implements CredentialManager {
  _FakeCredentialManager(this.vault);

  CredentialVault vault;

  @override
  Future<ActiveAccount?> activeAccount() async => vault.active;

  @override
  Future<void> clearAll() async {}

  @override
  Future<CredentialVault> loadVault() async => vault;

  @override
  Future<void> removeAccount(String accountId) async {}

  @override
  Future<ActiveAccount> saveAuthenticatedAccount({
    required Uri baseUri,
    required ClientAccount account,
  }) async {
    return vault.active!;
  }

  @override
  Future<void> setActiveAccount(String accountId) async {}
}

class _FakeAuthSessionService implements AuthSessionService {
  _FakeAuthSessionService({this.loginOutcome});

  final LoginOutcome? loginOutcome;
  String? submittedBaseUrl;
  String? submittedUsername;
  String? submittedPassword;
  String? submittedProfileId;
  String? submittedOtp;
  String? submittedRecoveryToken;
  String? importedCloudflareProfileId;
  Uri? importedCloudflareBaseUri;
  int importCloudflareCookiesCount = 0;

  @override
  Future<LoginOutcome> login({
    required String baseUrl,
    required String username,
    required String password,
    String? recaptcha,
    String? profileId,
  }) async {
    submittedBaseUrl = baseUrl;
    submittedUsername = username;
    submittedPassword = password;
    submittedProfileId = profileId;
    final outcome = loginOutcome;
    if (outcome != null) return outcome;

    return LoginNeedsTwoFactor(
      baseUri: Uri.parse('https://panel.example.com'),
      profileId: 'panel-1',
      confirmationToken: 'confirmation',
    );
  }

  @override
  Future<LoginOutcome> completeTwoFactor({
    required Uri baseUri,
    required String profileId,
    required String confirmationToken,
    String? csrfToken,
    String? authenticationCode,
    String? recoveryToken,
  }) async {
    submittedOtp = authenticationCode;
    submittedRecoveryToken = recoveryToken;
    throw const AppException('stop', layer: FailureLayer.validation);
  }

  @override
  Future<void> clearAccountSession({
    required AccountProfile account,
    required PanelProfile panel,
  }) async {}

  @override
  Future<void> forgetAccount({
    required AccountProfile account,
    required PanelProfile panel,
  }) async {}

  @override
  Future<ClientAccount> getAccount(ActiveAccount active) {
    throw UnimplementedError();
  }

  @override
  Future<void> importCloudflareCookies({
    required String profileId,
    required Uri baseUri,
  }) async {
    importCloudflareCookiesCount++;
    importedCloudflareProfileId = profileId;
    importedCloudflareBaseUri = baseUri;
  }

  @override
  Future<bool> isAuthenticated(ActiveAccount active) async => true;

  @override
  Future<void> logout(ActiveAccount active) async {}
}

class _FakeDashboardService implements DashboardService {
  _FakeDashboardService(
    this.snapshot, {
    this.refreshResults,
    this.refreshCompleter,
  }) : error = null,
       results = null;
  _FakeDashboardService.error(this.error)
    : refreshResults = null,
      refreshCompleter = null,
      snapshot = null,
      results = null;
  _FakeDashboardService.sequence(this.results)
    : refreshResults = null,
      refreshCompleter = null,
      snapshot = null,
      error = null;

  final DashboardSnapshot? snapshot;
  final Object? error;
  final List<Object>? results;
  final List<Object>? refreshResults;
  final Completer<DashboardSnapshot>? refreshCompleter;
  int loadCount = 0;
  int refreshStatsCount = 0;
  int refreshStatsInFlight = 0;
  int maxConcurrentRefreshStats = 0;

  @override
  Future<DashboardSnapshot> load(ActiveAccount activeAccount) async {
    loadCount++;
    final results = this.results;
    if (results != null) {
      final index = loadCount - 1;
      final result =
          results[index < results.length ? index : results.length - 1];
      if (result is DashboardSnapshot) return result;
      throw result;
    }

    final error = this.error;
    if (error != null) throw error;
    return snapshot!;
  }

  @override
  Future<DashboardSnapshot> refreshStats(DashboardSnapshot current) async {
    refreshStatsCount++;
    refreshStatsInFlight++;
    if (refreshStatsInFlight > maxConcurrentRefreshStats) {
      maxConcurrentRefreshStats = refreshStatsInFlight;
    }

    try {
      final completer = refreshCompleter;
      if (completer != null) return await completer.future;

      final results = refreshResults;
      if (results != null) {
        final index = refreshStatsCount - 1;
        final result =
            results[index < results.length ? index : results.length - 1];
        if (result is DashboardSnapshot) return result;
        throw result;
      }

      return snapshot ?? current;
    } finally {
      refreshStatsInFlight--;
    }
  }
}

class _FakeServerViewService implements ServerViewService {
  _FakeServerViewService(this.files);

  final List<ServerFileObject> files;

  @override
  Future<List<ServerFileObject>> listFiles(
    ActiveAccount activeAccount,
    String serverIdentifier, {
    required String directory,
  }) async {
    return files;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
