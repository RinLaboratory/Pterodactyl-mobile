import 'package:flutter_test/flutter_test.dart';
import 'package:pterodactyl_mobile/src/features/dashboard/presentation/dashboard_metrics.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/models/client_server.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/models/dashboard_server.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/models/resource_usage.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/models/server_allocation.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/models/server_limit.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/models/server_stats.dart';

void main() {
  group('dashboard metrics', () {
    test('builds online totals and stats error count', () {
      final overview = buildDashboardOverview(<DashboardServer>[
        _dashboardServer(name: 'one', state: 'running'),
        _dashboardServer(name: 'two', state: 'offline'),
        _dashboardServer(name: 'three', state: 'running', statsError: 'nope'),
      ]);

      expect(overview.totalServers, 3);
      expect(overview.onlineServers, 2);
      expect(overview.offlineServers, 1);
      expect(overview.statsErrors, 1);
      expect(overview.onlineFraction, '2/3');
    });

    test('selects hottest server by cpu before disk and memory', () {
      final cpuHot = _dashboardServer(
        name: 'cpu-hot',
        state: 'running',
        cpuAbsolute: 80,
        memoryBytes: 100 * 1024 * 1024,
        diskBytes: 100 * 1024 * 1024,
      );
      final resourceHot = _dashboardServer(
        name: 'resource-hot',
        state: 'running',
        cpuAbsolute: 70,
        memoryBytes: 900 * 1024 * 1024,
        diskBytes: 950 * 1024 * 1024,
      );

      final overview = buildDashboardOverview(<DashboardServer>[
        resourceHot,
        cpuHot,
      ]);

      expect(overview.hottestServer, cpuHot);
      expect(overview.hasHighLoad, isFalse);
      expect(overview.hottestLoad, .8);
    });

    test('breaks hottest server cpu ties by disk and then memory', () {
      final lowerDisk = _dashboardServer(
        name: 'lower-disk',
        state: 'running',
        cpuAbsolute: 80,
        diskBytes: 400 * 1024 * 1024,
        memoryBytes: 900 * 1024 * 1024,
      );
      final higherDisk = _dashboardServer(
        name: 'higher-disk',
        state: 'running',
        cpuAbsolute: 80,
        diskBytes: 700 * 1024 * 1024,
        memoryBytes: 100 * 1024 * 1024,
      );

      final diskOverview = buildDashboardOverview(<DashboardServer>[
        lowerDisk,
        higherDisk,
      ]);

      expect(diskOverview.hottestServer, higherDisk);

      final lowerMemory = _dashboardServer(
        name: 'lower-memory',
        state: 'running',
        cpuAbsolute: 80,
        diskBytes: 700 * 1024 * 1024,
        memoryBytes: 300 * 1024 * 1024,
      );
      final higherMemory = _dashboardServer(
        name: 'higher-memory',
        state: 'running',
        cpuAbsolute: 80,
        diskBytes: 700 * 1024 * 1024,
        memoryBytes: 800 * 1024 * 1024,
      );

      final memoryOverview = buildDashboardOverview(<DashboardServer>[
        lowerMemory,
        higherMemory,
      ]);

      expect(memoryOverview.hottestServer, higherMemory);
    });

    test('does not select offline servers as hottest server', () {
      final offlineHot = _dashboardServer(
        name: 'offline-hot',
        state: 'offline',
        cpuAbsolute: 100,
        diskBytes: 1000 * 1024 * 1024,
        memoryBytes: 1000 * 1024 * 1024,
      );
      final runningCool = _dashboardServer(
        name: 'running-cool',
        state: 'running',
        cpuAbsolute: 10,
        diskBytes: 100 * 1024 * 1024,
        memoryBytes: 100 * 1024 * 1024,
      );

      final overview = buildDashboardOverview(<DashboardServer>[
        offlineHot,
        runningCool,
      ]);

      expect(overview.hottestServer, runningCool);

      final offlineOnly = buildDashboardOverview(<DashboardServer>[
        offlineHot,
      ]);

      expect(offlineOnly.hottestServer, isNull);
      expect(offlineOnly.hottestLoad, 0);
    });

    test('handles snapshots without stats', () {
      final overview = buildDashboardOverview(<DashboardServer>[
        _dashboardServer(name: 'loading', state: 'running', withStats: false),
      ]);

      expect(overview.hasStats, isFalse);
      expect(overview.hottestLoad, 0);
      expect(overview.hasHighLoad, isFalse);
    });
  });
}

DashboardServer _dashboardServer({
  required String name,
  required String state,
  bool withStats = true,
  Object? statsError,
  double cpuAbsolute = 10,
  int memoryBytes = 256 * 1024 * 1024,
  int diskBytes = 512 * 1024 * 1024,
}) {
  return DashboardServer(
    server: ClientServer(
      identifier: name,
      uuid: '$name-uuid',
      name: name,
      node: 'node-a',
      description: '',
      status: state,
      serverOwner: true,
      isNodeUnderMaintenance: false,
      isTransferring: false,
      limits: const ServerLimits(
        memoryMb: 1000,
        swapMb: 0,
        diskMb: 1000,
        ioWeight: 500,
        cpuPercent: 100,
        oomDisabled: false,
      ),
      allocations: const <ServerAllocation>[],
    ),
    stats: withStats
        ? ServerStats(
            currentState: state,
            isSuspended: false,
            resources: ResourceUsage(
              memoryBytes: memoryBytes,
              cpuAbsolute: cpuAbsolute,
              diskBytes: diskBytes,
              networkRxBytes: 0,
              networkTxBytes: 0,
              uptime: 120000,
            ),
          )
        : null,
    statsError: statsError,
  );
}
