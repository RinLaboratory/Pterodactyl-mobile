import 'package:flutter/material.dart';
import 'package:pterodactyl_mobile/src/features/components/custom/server_view/console_command_input.dart';
import 'package:pterodactyl_mobile/src/features/components/custom/server_view/console_log_view.dart';
import 'package:pterodactyl_mobile/src/features/components/custom/server_view/server_control_panel.dart';
import 'package:pterodactyl_mobile/src/features/components/custom/server_view/server_metric_card.dart';
import 'package:pterodactyl_mobile/src/features/server_view/models/console_line.dart';
import 'package:pterodactyl_mobile/src/features/server_view/models/server_view_models.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/models/dashboard_server.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/models/server_stats.dart';

class ServerConsoleTab extends StatelessWidget {
  const ServerConsoleTab({
    super.key,
    required this.server,
    required this.connected,
    required this.lines,
    required this.onCommand,
    required this.onPowerSignal,
    this.stats,
  });

  final DashboardServer server;
  final ServerStats? stats;
  final bool connected;
  final List<ConsoleLine> lines;
  final Future<bool> Function(String command) onCommand;
  final ValueChanged<ServerPowerSignal> onPowerSignal;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
      children: <Widget>[
        ServerControlPanel(
          server: server,
          connected: connected,
          onPowerSignal: onPowerSignal,
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Column(
            children: <Widget>[
              ConsoleLogView(lines: lines),
              ConsoleCommandInput(enabled: connected, onSubmitted: onCommand),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ServerMetricGrid(server: server, stats: stats),
      ],
    );
  }
}
