import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pterodactyl_mobile/src/features/auth/presentation/login_screen.dart';
import 'package:pterodactyl_mobile/src/features/components/custom/account_manager/screen.dart';
import 'package:pterodactyl_mobile/src/features/dashboard/presentation/dashboard_screen.dart';
import 'package:pterodactyl_mobile/src/features/server_view/presentation/server_view_screen.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/models/dashboard_server.dart';

import 'session_gate_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        builder: (context, state) => const SessionGateScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) {
          final extra = state.extra;
          final prefill = extra is LoginPrefill
              ? extra
              : LoginPrefill(
                  baseUrl: state.uri.queryParameters['panel'],
                  username: state.uri.queryParameters['user'],
                );
          return LoginScreen(prefill: prefill);
        },
      ),
      GoRoute(
        path: '/accounts',
        builder: (context, state) => const AccountManagerScreen(),
      ),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: '/servers/:serverId',
        builder: (context, state) {
          final extra = state.extra;
          return ServerViewScreen(
            serverId: state.pathParameters['serverId'] ?? '',
            initialServer: extra is DashboardServer ? extra : null,
          );
        },
      ),
    ],
  );
});
