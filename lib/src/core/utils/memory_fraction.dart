import 'package:pterodactyl_mobile/src/core/utils/format_bytes.dart';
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

String memoryUsageLabel(DashboardServer server) {
  final stats = server.stats;
  if (stats == null) return '--';
  final limit = server.server.limits.memoryMb;
  if (limit <= 0) return formatBytes(stats.resources.memoryBytes);
  return _percent(memoryFraction(server) * 100);
}

String _percent(double value) {
  final digits = value >= 10 ? 0 : 1;
  return '${value.toStringAsFixed(digits)}%';
}
