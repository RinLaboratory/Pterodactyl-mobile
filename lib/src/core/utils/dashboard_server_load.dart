import 'package:pterodactyl_mobile/src/pterodactyl/models/dashboard_server.dart';

import './cpu_fraction.dart';
import './memory_fraction.dart';
import './disk_fraction.dart';

double dashboardServerLoad(DashboardServer server) {
  final stats = server.stats;
  if (stats == null) return 0;
  return <double>[
    cpuFraction(server),
    memoryFraction(server),
    diskFraction(server),
  ].reduce((value, element) => value > element ? value : element);
}
