import 'package:pterodactyl_mobile/src/pterodactyl/models/dashboard_server.dart';

double cpuFraction(DashboardServer server) {
  final stats = server.stats;
  if (stats == null) return 0;
  final limit = server.server.limits.cpuPercent;
  if (limit <= 0) {
    return (stats.resources.cpuAbsolute / 100).clamp(0.0, 1.0).toDouble();
  }
  return (stats.resources.cpuAbsolute / limit).clamp(0.0, 1.0).toDouble();
}
