import 'package:pterodactyl_mobile/src/core/utils/dashboard_server_load.dart';
import 'package:pterodactyl_mobile/src/core/utils/server_state.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/models/dashboard_server.dart';

class DashboardOverview {
  const DashboardOverview({
    required this.totalServers,
    required this.onlineServers,
    required this.statsErrors,
    required this.hottestServer,
    required this.hottestLoad,
  });

  final int totalServers;
  final int onlineServers;
  final int statsErrors;
  final DashboardServer? hottestServer;
  final double hottestLoad;

  int get offlineServers => totalServers - onlineServers;
  bool get hasStats => hottestServer != null;
  bool get hasHighLoad => hottestLoad >= .85;
  String get onlineFraction => '$onlineServers/$totalServers';
}

DashboardOverview buildDashboardOverview(List<DashboardServer> servers) {
  DashboardServer? hottestServer;
  var hottestLoad = 0.0;
  var onlineServers = 0;
  var statsErrors = 0;

  for (final server in servers) {
    if (isServerOnline(server)) onlineServers++;
    if (server.statsError != null) statsErrors++;

    if (server.stats == null) continue;
    final load = dashboardServerLoad(server);
    if (hottestServer == null || load > hottestLoad) {
      hottestServer = server;
      hottestLoad = load;
    }
  }

  return DashboardOverview(
    totalServers: servers.length,
    onlineServers: onlineServers,
    statsErrors: statsErrors,
    hottestServer: hottestServer,
    hottestLoad: hottestLoad,
  );
}
