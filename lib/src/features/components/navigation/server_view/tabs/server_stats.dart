import 'package:flutter/material.dart';
import 'package:pterodactyl_mobile/src/features/components/custom/server_view/server_chart_card.dart';
import 'package:pterodactyl_mobile/src/features/components/custom/server_view/server_metric_card.dart';
import 'package:pterodactyl_mobile/src/features/components/custom/empty_state.dart';
import 'package:pterodactyl_mobile/src/features/server_view/models/server_runtime_sample.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/models/dashboard_server.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/models/server_stats.dart';

class ServerStatsTab extends StatelessWidget {
  const ServerStatsTab({
    super.key,
    required this.server,
    required this.samples,
    this.stats,
  });

  final DashboardServer server;
  final ServerStats? stats;
  final List<ServerRuntimeSample> samples;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
      children: <Widget>[
        ServerMetricGrid(server: server, stats: stats),
        const SizedBox(height: 12),
        if (samples.isEmpty)
          const AppEmptyState(
            icon: Icons.show_chart_outlined,
            title: 'Sin datos realtime',
            message: 'Los graficos apareceran cuando llegue el primer evento.',
          )
        else
          ServerCharts(samples: samples),
      ],
    );
  }
}
