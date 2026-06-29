import 'package:pterodactyl_mobile/src/pterodactyl/models/dashboard_server.dart';

double memoryFraction(DashboardServer server) {
  final stats = server.stats;
  if (stats == null) return 0;
  final limit = server.server.limits.memoryMb;
  if (limit <= 0) return 0;
  return (stats.resources.memoryBytes / 1024 / 1024 / limit)
      .clamp(0.0, 1.0)
      .toDouble();
}
