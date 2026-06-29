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

    test('selects hottest server from resource fractions', () {
      final hot = _dashboardServer(
        name: 'hot',
        state: 'running',
        memoryBytes: 900 * 1024 * 1024,
      );
      final cool = _dashboardServer(
        name: 'cool',
        state: 'running',
        cpuAbsolute: 25,
      );

      final overview = buildDashboardOverview(<DashboardServer>[cool, hot]);

      expect(overview.hottestServer, hot);
      expect(overview.hasHighLoad, isTrue);
      expect(overview.hottestLoad, .9);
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
