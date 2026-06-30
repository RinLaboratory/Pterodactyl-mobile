import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:pterodactyl_mobile/src/core/theme/app_theme.dart';
import 'package:pterodactyl_mobile/src/core/utils/format_bytes.dart';
import 'package:pterodactyl_mobile/src/features/components/providers/app_surface.dart';
import 'package:pterodactyl_mobile/src/features/server_view/models/server_runtime_sample.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class ServerCharts extends StatelessWidget {
  const ServerCharts({super.key, required this.samples});

  final List<ServerRuntimeSample> samples;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    return Column(
      children: <Widget>[
        ServerChartCard(
          title: 'CPU Load',
          unitLabel: '%',
          color: colors.primary,
          values: samples
              .map((sample) => sample.resources.cpuAbsolute)
              .toList(growable: false),
        ),
        const SizedBox(height: 10),
        ServerChartCard(
          title: 'Memory',
          unitLabel: 'MB',
          color: colors.success,
          values: samples
              .map((sample) => sample.resources.memoryBytes / 1024 / 1024)
              .toList(growable: false),
        ),
        const SizedBox(height: 10),
        _NetworkChartCard(samples: samples),
      ],
    );
  }
}

class ServerChartCard extends StatelessWidget {
  const ServerChartCard({
    super.key,
    required this.title,
    required this.unitLabel,
    required this.color,
    required this.values,
  });

  final String title;
  final String unitLabel;
  final Color color;
  final List<double> values;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    final maxValue = _maxValue(values);
    return AppSurface(
      padding: const EdgeInsets.all(12),
      child: SizedBox(
        height: 150,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              title,
              style: theme.textTheme.small.copyWith(
                color: colors.foreground,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: LineChart(
                LineChartData(
                  minX: 0,
                  maxX: math.max(values.length - 1, 1).toDouble(),
                  minY: 0,
                  maxY: maxValue,
                  lineTouchData: const LineTouchData(enabled: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 44,
                        interval: maxValue / 2,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            '${value.toStringAsFixed(0)}$unitLabel',
                            style: theme.textTheme.small.copyWith(
                              color: colors.mutedForeground,
                              fontSize: 9,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: maxValue / 2,
                    getDrawingHorizontalLine: (_) =>
                        FlLine(color: colors.border, strokeWidth: 1),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: <LineChartBarData>[
                    LineChartBarData(
                      spots: _spots(values),
                      color: color,
                      barWidth: 2,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: true,
                        color: color.withValues(alpha: .22),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<FlSpot> _spots(List<double> values) {
    if (values.isEmpty) return const <FlSpot>[FlSpot(0, 0), FlSpot(1, 0)];
    return <FlSpot>[
      for (var index = 0; index < values.length; index++)
        FlSpot(index.toDouble(), values[index]),
    ];
  }

  double _maxValue(List<double> values) {
    final peak = values.fold<double>(0, math.max);
    if (peak <= 0) return 1;
    return peak * 1.18;
  }
}

class _NetworkChartCard extends StatelessWidget {
  const _NetworkChartCard({required this.samples});

  final List<ServerRuntimeSample> samples;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    final inbound = samples
        .map((sample) => sample.networkRxRateBytes)
        .toList(growable: false);
    final outbound = samples
        .map((sample) => sample.networkTxRateBytes)
        .toList(growable: false);
    final maxValue = math.max(_maxValue(inbound), _maxValue(outbound));

    return AppSurface(
      padding: const EdgeInsets.all(12),
      child: SizedBox(
        height: 150,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    'Network',
                    style: theme.textTheme.small.copyWith(
                      color: colors.foreground,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                _Legend(color: colors.warning, label: 'In'),
                const SizedBox(width: 8),
                _Legend(color: colors.primary, label: 'Out'),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: LineChart(
                LineChartData(
                  minX: 0,
                  maxX: math.max(samples.length - 1, 1).toDouble(),
                  minY: 0,
                  maxY: maxValue,
                  lineTouchData: const LineTouchData(enabled: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 46,
                        interval: maxValue / 2,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            '${formatBytes(value.round())}/s',
                            style: theme.textTheme.small.copyWith(
                              color: colors.mutedForeground,
                              fontSize: 9,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: maxValue / 2,
                    getDrawingHorizontalLine: (_) =>
                        FlLine(color: colors.border, strokeWidth: 1),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: <LineChartBarData>[
                    _line(inbound, colors.warning),
                    _line(outbound, colors.primary),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  LineChartBarData _line(List<double> values, Color color) {
    final spots = values.isEmpty
        ? const <FlSpot>[FlSpot(0, 0), FlSpot(1, 0)]
        : <FlSpot>[
            for (var index = 0; index < values.length; index++)
              FlSpot(index.toDouble(), values[index]),
          ];
    return LineChartBarData(
      spots: spots,
      color: color,
      barWidth: 2,
      dotData: const FlDotData(show: false),
    );
  }

  double _maxValue(List<double> values) {
    final peak = values.fold<double>(0, math.max);
    if (peak <= 0) return 1;
    return peak * 1.18;
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(Icons.circle, size: 8, color: color),
        const SizedBox(width: 4),
        Text(label, style: theme.textTheme.small),
      ],
    );
  }
}
