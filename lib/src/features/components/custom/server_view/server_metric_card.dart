import 'package:flutter/material.dart';
import 'package:pterodactyl_mobile/src/core/theme/app_theme.dart';
import 'package:pterodactyl_mobile/src/core/utils/format_bytes.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/models/dashboard_server.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/models/server_stats.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class ServerMetricGrid extends StatelessWidget {
  const ServerMetricGrid({super.key, required this.server, this.stats});

  final DashboardServer server;
  final ServerStats? stats;

  @override
  Widget build(BuildContext context) {
    final data = stats ?? server.stats;
    final resources = data?.resources;
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 1.8,
      children: <Widget>[
        ServerMetricCard(
          icon: Icons.memory_outlined,
          title: 'CPU Load',
          value: resources == null
              ? '--'
              : '${resources.cpuAbsolute.toStringAsFixed(0)}%',
          subtitle: '/ ${server.server.limits.cpuPercent}%',
          color: ShadTheme.of(context).colorScheme.primary,
        ),
        ServerMetricCard(
          icon: Icons.developer_board_outlined,
          title: 'Memory',
          value: resources == null ? '--' : formatBytes(resources.memoryBytes),
          subtitle: server.server.limits.memoryMb <= 0
              ? ''
              : '/ ${server.server.limits.memoryMb} MB',
          color: ShadTheme.of(context).colorScheme.success,
        ),
        ServerMetricCard(
          icon: Icons.storage_outlined,
          title: 'Storage',
          value: resources == null ? '--' : formatBytes(resources.diskBytes),
          subtitle: server.server.limits.diskMb <= 0
              ? ''
              : '/ ${server.server.limits.diskMb} MB',
          color: ShadTheme.of(context).colorScheme.warning,
        ),
        ServerMetricCard(
          icon: Icons.sync_alt,
          title: 'Network',
          value: resources == null
              ? '--'
              : 'In: ${formatBytes(resources.networkRxBytes)}',
          subtitle: resources == null
              ? ''
              : 'Out: ${formatBytes(resources.networkTxBytes)}',
          color: ShadTheme.of(context).colorScheme.mutedForeground,
        ),
      ],
    );
  }
}

class ServerMetricCard extends StatelessWidget {
  const ServerMetricCard({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String value;
  final String subtitle;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.card,
        border: Border.all(color: colors.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .16),
              borderRadius: BorderRadius.circular(7),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.small.copyWith(
                    color: colors.mutedForeground,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.h4.copyWith(color: colors.foreground),
                ),
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.small.copyWith(
                      color: colors.mutedForeground,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
