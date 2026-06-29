import 'package:flutter/material.dart';
import 'package:pterodactyl_mobile/src/core/utils/format_bytes.dart';
import 'package:pterodactyl_mobile/src/core/utils/memory_fraction.dart';
import 'package:pterodactyl_mobile/src/core/utils/server_state.dart';
import 'package:pterodactyl_mobile/src/core/utils/state_color.dart';
import 'package:pterodactyl_mobile/src/features/components/custom/status_badge.dart';
import 'package:pterodactyl_mobile/src/features/components/providers/app_surface.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/models/dashboard_server.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class ServerListCard extends StatelessWidget {
  const ServerListCard({super.key, required this.server});

  final DashboardServer server;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    final stats = server.stats;
    final statusColor = stateColor(context, serverState(server));

    return AppSurface(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  server.server.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.h4.copyWith(
                    color: colors.foreground,
                  ),
                ),
                const SizedBox(height: 6),
                if (stats == null)
                  Text(
                    server.statsError == null
                        ? 'Cargando estadisticas...'
                        : 'No se pudieron cargar las estadisticas.',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.small.copyWith(
                      color: colors.mutedForeground,
                    ),
                  )
                else
                  Wrap(
                    spacing: 10,
                    runSpacing: 4,
                    children: <Widget>[
                      _InlineMetric(
                        icon: Icons.memory_outlined,
                        value: _percent(stats.resources.cpuAbsolute),
                      ),
                      _InlineMetric(
                        icon: Icons.developer_board_outlined,
                        value: _percent(memoryFraction(server) * 100),
                      ),
                      _InlineMetric(
                        icon: Icons.storage_outlined,
                        value: formatBytes(stats.resources.diskBytes),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          StatusBadge(
            label: serverStateLabel(server).toUpperCase(),
            color: statusColor,
          ),
          const SizedBox(width: 8),
          Icon(Icons.chevron_right, size: 20, color: colors.mutedForeground),
        ],
      ),
    );
  }

  String _percent(double value) {
    final digits = value >= 10 ? 0 : 1;
    return '${value.toStringAsFixed(digits)}%';
  }
}

class _InlineMetric extends StatelessWidget {
  const _InlineMetric({required this.icon, required this.value});

  final IconData icon;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 12, color: colors.mutedForeground),
        const SizedBox(width: 3),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.small.copyWith(
            color: colors.mutedForeground,
          ),
        ),
      ],
    );
  }
}
