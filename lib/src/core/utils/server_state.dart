import 'package:pterodactyl_mobile/src/pterodactyl/models/dashboard_server.dart';

bool isServerOnline(DashboardServer server) {
  return serverState(server) == 'running';
}

String serverState(DashboardServer server) {
  return server.stats?.currentState ?? server.server.status ?? 'unknown';
}

String serverStateLabel(DashboardServer server) {
  return switch (serverState(server)) {
    'running' => 'Online',
    'starting' => 'Iniciando',
    'stopping' => 'Deteniendo',
    'offline' => 'Offline',
    'unknown' => 'Desconocido',
    final state => state,
  };
}
