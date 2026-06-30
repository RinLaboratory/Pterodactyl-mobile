import 'package:flutter/material.dart';
import 'package:pterodactyl_mobile/src/core/theme/app_theme.dart';
import 'package:pterodactyl_mobile/src/core/utils/format_bytes.dart';
import 'package:pterodactyl_mobile/src/core/utils/format_duration.dart';
import 'package:pterodactyl_mobile/src/core/utils/memory_fraction.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/models/dashboard_server.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class HottestServerCard extends StatelessWidget {
  const HottestServerCard({
    super.key,
    required this.server,
    this.highlighted = false,
    this.onTap,
  });

  final DashboardServer server;
  final bool highlighted;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    final stats = server.stats;
    final description = server.server.description.trim();

    final content = Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colors.card,
        border: Border.all(color: highlighted ? colors.warning : colors.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: <Widget>[
            if (highlighted) Container(width: 3, color: colors.warning),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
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
                              if (description.isNotEmpty) ...<Widget>[
                                const SizedBox(height: 3),
                                Text(
                                  description,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.small.copyWith(
                                    color: colors.mutedForeground,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        _UptimeLabel(
                          value: stats == null
                              ? '--'
                              : formatDuration(stats.resources.uptime),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (stats == null)
                      Text(
                        server.statsError == null
                            ? 'Cargando estadisticas...'
                            : 'No se pudieron cargar las estadisticas.',
                        style: theme.textTheme.muted.copyWith(
                          color: colors.mutedForeground,
                        ),
                      )
                    else
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: _MetricTile(
                              icon: Icons.memory_outlined,
                              value: _percent(stats.resources.cpuAbsolute),
                              color: colors.primary,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: _MetricTile(
                              icon: Icons.developer_board_outlined,
                              value: memoryUsageLabel(server),
                              color: colors.success,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: _MetricTile(
                              icon: Icons.storage_outlined,
                              value: formatBytes(stats.resources.diskBytes),
                              color: colors.warning,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (onTap == null) return content;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: content,
      ),
    );
  }

  String _percent(double value) {
    final digits = value >= 10 ? 0 : 1;
    return '${value.toStringAsFixed(digits)}%';
  }
}

class _UptimeLabel extends StatelessWidget {
  const _UptimeLabel({required this.value});

  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(Icons.schedule_outlined, size: 13, color: colors.mutedForeground),
        const SizedBox(width: 4),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.small.copyWith(color: colors.mutedForeground),
        ),
      ],
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.icon,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: colors.secondary.withValues(alpha: .55),
        border: Border.all(color: colors.border),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 16, color: color),
          const SizedBox(height: 8),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: theme.textTheme.h4.copyWith(color: colors.foreground),
          ),
        ],
      ),
    );
  }
}
