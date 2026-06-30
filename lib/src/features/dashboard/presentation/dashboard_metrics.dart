import 'package:pterodactyl_mobile/src/core/utils/cpu_fraction.dart';
import 'package:pterodactyl_mobile/src/core/utils/disk_fraction.dart';
import 'package:pterodactyl_mobile/src/core/utils/memory_fraction.dart';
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
  _HottestServerScore? hottestScore;
  var hottestLoad = 0.0;
  var onlineServers = 0;
  var statsErrors = 0;

  for (final server in servers) {
    if (isServerOnline(server)) onlineServers++;
    if (server.statsError != null) statsErrors++;

    if (server.stats == null) continue;
    if (!isServerOnline(server)) continue;

    final score = _HottestServerScore.fromServer(server);
    if (hottestScore == null || score.isHotterThan(hottestScore)) {
      hottestServer = server;
      hottestScore = score;
      hottestLoad = score.load;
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

class _HottestServerScore {
  const _HottestServerScore({
    required this.cpu,
    required this.disk,
    required this.memory,
  });

  factory _HottestServerScore.fromServer(DashboardServer server) {
    return _HottestServerScore(
      cpu: cpuFraction(server),
      disk: diskFraction(server),
      memory: memoryFraction(server),
    );
  }

  final double cpu;
  final double disk;
  final double memory;

  double get load {
    return <double>[
      cpu,
      disk,
      memory,
    ].reduce((value, element) => value > element ? value : element);
  }

  bool isHotterThan(_HottestServerScore other) {
    final cpuComparison = cpu.compareTo(other.cpu);
    if (cpuComparison != 0) return cpuComparison > 0;

    final diskComparison = disk.compareTo(other.disk);
    if (diskComparison != 0) return diskComparison > 0;

    return memory.compareTo(other.memory) > 0;
  }
}
