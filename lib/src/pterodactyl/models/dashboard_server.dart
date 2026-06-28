import './client_server.dart';
import './server_stats.dart';

class DashboardServer {
  const DashboardServer({required this.server, this.stats, this.statsError});

  final ClientServer server;
  final ServerStats? stats;
  final Object? statsError;
}
