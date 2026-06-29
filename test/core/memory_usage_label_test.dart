import 'package:flutter_test/flutter_test.dart';
import 'package:pterodactyl_mobile/src/core/utils/memory_fraction.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/models/client_server.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/models/dashboard_server.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/models/resource_usage.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/models/server_allocation.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/models/server_limit.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/models/server_stats.dart';

void main() {
  group('memoryUsageLabel', () {
    test('shows percentage when memory limit is set', () {
      final server = _dashboardServer(
        memoryMb: 1024,
        memoryBytes: 512 * 1024 * 1024,
      );

      expect(memoryUsageLabel(server), '50%');
    });

    test('shows absolute usage when memory limit is zero', () {
      final server = _dashboardServer(
        memoryMb: 0,
        memoryBytes: 512 * 1024 * 1024,
      );

      expect(memoryUsageLabel(server), '512 MB');
    });

    test('shows absolute usage when memory limit is negative', () {
      final server = _dashboardServer(
        memoryMb: -1,
        memoryBytes: 512 * 1024 * 1024,
      );

      expect(memoryUsageLabel(server), '512 MB');
    });

    test('returns placeholder without stats', () {
      final server = _dashboardServer(withStats: false);

      expect(memoryUsageLabel(server), '--');
    });
  });
}

DashboardServer _dashboardServer({
  bool withStats = true,
  int memoryMb = 1024,
  int memoryBytes = 256 * 1024 * 1024,
}) {
  return DashboardServer(
    server: ClientServer(
      identifier: 'server',
      uuid: 'server-uuid',
      name: 'Server',
      node: 'node-a',
      description: '',
      status: 'running',
      serverOwner: true,
      isNodeUnderMaintenance: false,
      isTransferring: false,
      limits: ServerLimits(
        memoryMb: memoryMb,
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
            currentState: 'running',
            isSuspended: false,
            resources: ResourceUsage(
              memoryBytes: memoryBytes,
              cpuAbsolute: 10,
              diskBytes: 512 * 1024 * 1024,
              networkRxBytes: 0,
              networkTxBytes: 0,
              uptime: 120000,
            ),
          )
        : null,
  );
}
