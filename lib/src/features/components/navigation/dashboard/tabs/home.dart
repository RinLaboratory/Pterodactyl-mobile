import 'package:flutter/material.dart';
import 'package:pterodactyl_mobile/src/core/theme/app_theme.dart';
import 'package:pterodactyl_mobile/src/features/components/custom/dashboard/server_card.dart';
import 'package:pterodactyl_mobile/src/features/components/custom/dashboard/stats_card.dart';
import 'package:pterodactyl_mobile/src/features/components/custom/empty_state.dart';
import 'package:pterodactyl_mobile/src/features/components/custom/status_badge.dart';
import 'package:pterodactyl_mobile/src/features/components/navigation/section_title.dart';
import 'package:pterodactyl_mobile/src/features/dashboard/dashboard_service.dart';
import 'package:pterodactyl_mobile/src/features/dashboard/presentation/dashboard_metrics.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class _NoStatsPanel extends StatelessWidget {
  const _NoStatsPanel();

  @override
  Widget build(BuildContext context) {
    return const AppEmptyState(
      icon: Icons.speed_outlined,
      title: 'Sin estadisticas',
      message: 'No hay metricas cargadas para comparar servidores.',
    );
  }
}

class HomeTab extends StatelessWidget {
  const HomeTab({
    super.key,
    required this.snapshot,
    required this.overview,
    required this.onShowAllServers,
  });

  final DashboardSnapshot snapshot;
  final DashboardOverview overview;
  final VoidCallback onShowAllServers;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    final hottestServer = overview.hottestServer;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: StatTile(
                title: 'Global status',
                value: overview.onlineFraction,
                subtitle: 'servers online',
                icon: Icons.dns_outlined,
                color: colors.primary,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatTile(
                title: 'Stats health',
                value: overview.statsErrors == 0 ? 'Stable' : 'Partial',
                subtitle: overview.statsErrors == 0
                    ? 'all stats loaded'
                    : '${overview.statsErrors} stats failed',
                icon: Icons.monitor_heart_outlined,
                color: overview.statsErrors == 0
                    ? colors.success
                    : colors.warning,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SectionTitle(
          title: 'Hottest server',
          trailing: overview.hasHighLoad
              ? StatusBadge(
                  label: 'High load',
                  color: colors.highLoad,
                  icon: Icons.local_fire_department_outlined,
                )
              : null,
        ),
        const SizedBox(height: 8),
        if (hottestServer == null)
          const _NoStatsPanel()
        else
          ServerCard(server: hottestServer, highlighted: overview.hasHighLoad),
        const SizedBox(height: 16),
        SectionTitle(
          title: 'Server list',
          trailing: TextButton(
            onPressed: onShowAllServers,
            child: const Text('Show all'),
          ),
        ),
        const SizedBox(height: 8),
        if (snapshot.servers.isEmpty)
          const AppEmptyState(
            icon: Icons.storage_outlined,
            title: 'Sin servidores',
            message: 'Esta cuenta no tiene servidores visibles.',
          )
        else
          for (final server in snapshot.servers.take(4)) ...<Widget>[
            ServerCard(server: server, compact: true),
            const SizedBox(height: 10),
          ],
      ],
    );
  }
}
