import 'package:flutter/material.dart';
import 'package:pterodactyl_mobile/src/core/theme/app_theme.dart';
import 'package:pterodactyl_mobile/src/core/utils/format_duration.dart';
import 'package:pterodactyl_mobile/src/core/utils/server_state.dart';
import 'package:pterodactyl_mobile/src/features/components/providers/app_surface.dart';
import 'package:pterodactyl_mobile/src/features/server_view/models/server_view_models.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/models/dashboard_server.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class ServerControlPanel extends StatelessWidget {
  const ServerControlPanel({
    super.key,
    required this.server,
    required this.connected,
    required this.onPowerSignal,
  });

  final DashboardServer server;
  final bool connected;
  final ValueChanged<ServerPowerSignal> onPowerSignal;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    final allocation =
        server.server.primaryAllocation?.address ?? 'Sin allocation';
    final stats = server.stats;

    return AppSurface(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: <Widget>[
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [
                        _InfoPill(
                          icon: Icons.schedule_outlined,
                          value: stats == null
                              ? '--'
                              : formatDuration(stats.resources.uptime),
                        ),
                        _InfoPill(icon: Icons.wifi_outlined, value: allocation),
                      ],
                    ),
                  ],
                ),
              ),
              Row(
                children: <Widget>[
                  Visibility(
                    visible: serverState(server) == "offline",
                    child: _PowerButton(
                      tooltip: 'Start',
                      icon: Icons.play_arrow,
                      color: colors.success,
                      onPressed: () => onPowerSignal(ServerPowerSignal.start),
                    ),
                  ),

                  Visibility(
                    visible: serverState(server) == "running",
                    child: Row(
                      children: [
                        const SizedBox(width: 10),
                        _PowerButton(
                          tooltip: 'Restart',
                          icon: Icons.refresh,
                          color: colors.primary,
                          onPressed: () =>
                              onPowerSignal(ServerPowerSignal.restart),
                        ),
                      ],
                    ),
                  ),

                  Visibility(
                    visible:
                        serverState(server) == "running" ||
                        serverState(server) == "starting",
                    child: Row(
                      children: [
                        const SizedBox(width: 10),
                        _PowerButton(
                          tooltip: 'Stop',
                          icon: Icons.power_settings_new,
                          color: colors.destructive,
                          onPressed: () =>
                              onPowerSignal(ServerPowerSignal.stop),
                        ),
                      ],
                    ),
                  ),

                  Visibility(
                    visible: serverState(server) == "stopping",
                    child: Row(
                      children: [
                        const SizedBox(width: 10),
                        _PowerButton(
                          tooltip: 'Kill',
                          icon: Icons.fire_extinguisher,
                          color: colors.destructive,
                          onPressed: () =>
                              onPowerSignal(ServerPowerSignal.kill),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.icon, required this.value});

  final IconData icon;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 14, color: colors.mutedForeground),
        const SizedBox(width: 5),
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

class _PowerButton extends StatelessWidget {
  const _PowerButton({
    required this.tooltip,
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    return Tooltip(
      message: tooltip,
      child: SizedBox(
        width: 46,
        height: 42,
        child: IconButton(
          onPressed: onPressed,
          style: IconButton.styleFrom(
            backgroundColor: colors.secondary,
            foregroundColor: color,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
              side: BorderSide(color: colors.border),
            ),
          ),
          icon: Icon(icon, size: 20),
        ),
      ),
    );
  }
}
