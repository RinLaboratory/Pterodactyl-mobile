import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../../core/theme/app_theme.dart';
import '../../providers/app_surface.dart';
import '../../../../core/utils/state_color.dart';
import '../../../../core/utils/server_state.dart';
import '../status_badge.dart';
import '../../../../pterodactyl/models/dashboard_server.dart';
import '../../../../core/utils/format_bytes.dart';
import '../../../../core/utils/cpu_fraction.dart';
import '../../../../core/utils/memory_fraction.dart';
import '../../../../core/utils/disk_fraction.dart';
import '../../../../core/utils/format_duration.dart';

class _MetricLine extends StatelessWidget {
  const _MetricLine({
    required this.label,
    required this.value,
    required this.fraction,
    required this.color,
  });

  final String label;
  final String value;
  final double fraction;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.small.copyWith(
                    color: colors.foreground,
                  ),
                ),
              ),
              Text(
                value,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.small.copyWith(
                  color: colors.mutedForeground,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: fraction,
              minHeight: 7,
              color: color,
              backgroundColor: colors.muted,
            ),
          ),
        ],
      ),
    );
  }
}

class ServerCard extends StatelessWidget {
  const ServerCard({
    super.key,
    required this.server,
    this.compact = false,
    this.highlighted = false,
  });

  final DashboardServer server;
  final bool compact;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    final stats = server.stats;
    final allocation =
        server.server.primaryAllocation?.address ?? 'Sin allocation';
    final statusColor = stateColor(context, serverState(server));

    return AppSurface(
      borderColor: highlighted ? colors.warning : colors.border,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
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
                    const SizedBox(height: 2),
                    Text(
                      '${server.server.node} - $allocation',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.muted.copyWith(
                        color: colors.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
              StatusBadge(label: serverStateLabel(server), color: statusColor),
            ],
          ),
          if (server.server.description.isNotEmpty && !compact) ...<Widget>[
            const SizedBox(height: 10),
            Text(
              server.server.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.muted.copyWith(
                color: colors.mutedForeground,
              ),
            ),
          ],
          const SizedBox(height: 14),
          if (stats == null)
            Text(
              server.statsError == null
                  ? 'Cargando estadisticas...'
                  : 'No se pudieron cargar las estadisticas.',
              style: theme.textTheme.muted.copyWith(
                color: colors.mutedForeground,
              ),
            )
          else ...<Widget>[
            _MetricLine(
              label: 'CPU',
              value: '${stats.resources.cpuAbsolute.toStringAsFixed(1)}%',
              fraction: cpuFraction(server),
              color: _metricColor(context, cpuFraction(server)),
            ),
            _MetricLine(
              label: 'RAM',
              value:
                  '${formatBytes(stats.resources.memoryBytes)} / ${server.server.limits.memoryMb} MB',
              fraction: memoryFraction(server),
              color: _metricColor(context, memoryFraction(server)),
            ),
            if (!compact)
              _MetricLine(
                label: 'Disco',
                value:
                    '${formatBytes(stats.resources.diskBytes)} / ${server.server.limits.diskMb} MB',
                fraction: diskFraction(server),
                color: _metricColor(context, diskFraction(server)),
              ),
            if (!compact) ...<Widget>[
              const SizedBox(height: 2),
              Text(
                'Uptime ${formatDuration(stats.resources.uptime)}',
                style: theme.textTheme.muted.copyWith(
                  color: colors.mutedForeground,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Color _metricColor(BuildContext context, double value) {
    final colors = ShadTheme.of(context).colorScheme;
    if (value >= .85) return colors.highLoad;
    if (value >= .7) return colors.warning;
    return colors.primary;
  }
}
