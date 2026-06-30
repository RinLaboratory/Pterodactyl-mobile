import 'package:flutter/material.dart';
import 'package:pterodactyl_mobile/src/core/theme/app_theme.dart';
import 'package:pterodactyl_mobile/src/features/components/custom/dashboard/hottest_server_card.dart';
import 'package:pterodactyl_mobile/src/features/components/custom/dashboard/server_list_card.dart';
import 'package:pterodactyl_mobile/src/features/components/custom/dashboard/stats_card.dart';
import 'package:pterodactyl_mobile/src/features/components/custom/empty_state.dart';
import 'package:pterodactyl_mobile/src/features/components/navigation/section_title.dart';
import 'package:pterodactyl_mobile/src/features/components/navigation/dashboard/tabs/dashboard_tab_title.dart';
import 'package:pterodactyl_mobile/src/features/components/providers/app_surface.dart';
import 'package:pterodactyl_mobile/src/features/dashboard/dashboard_service.dart';
import 'package:pterodactyl_mobile/src/features/dashboard/presentation/dashboard_metrics.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/models/dashboard_server.dart';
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

class _LastIncidentTile extends StatelessWidget {
  const _LastIncidentTile();

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    return AppSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Last incident',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.small.copyWith(
              color: colors.mutedForeground,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'No hay incidentes recientes.',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.muted.copyWith(color: colors.foreground),
          ),
        ],
      ),
    );
  }
}

class _HighLoadLabel extends StatelessWidget {
  const _HighLoadLabel();

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(
          Icons.local_fire_department_outlined,
          size: 14,
          color: colors.highLoad,
        ),
        const SizedBox(width: 4),
        Text(
          'HIGH LOAD',
          style: theme.textTheme.small.copyWith(
            color: colors.highLoad,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class HomeTab extends StatelessWidget {
  const HomeTab({
    super.key,
    required this.snapshot,
    required this.overview,
    required this.onShowAllServers,
    required this.onOpenServer,
  });

  final DashboardSnapshot snapshot;
  final DashboardOverview overview;
  final VoidCallback onShowAllServers;
  final ValueChanged<DashboardServer> onOpenServer;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    final hottestServer = overview.hottestServer;
    final account = snapshot.activeAccount.account;
    final greetingName = _greetingName(
      displayName: account.displayName,
      username: account.username,
      email: account.email,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        DashboardTabTitle('Hello $greetingName'),
        const SizedBox(height: 18),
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
            const Expanded(child: _LastIncidentTile()),
          ],
        ),
        const SizedBox(height: 14),
        SectionTitle(
          title: 'Hottest server',
          trailing: overview.hasHighLoad ? const _HighLoadLabel() : null,
        ),
        const SizedBox(height: 8),
        if (hottestServer == null)
          const _NoStatsPanel()
        else
          HottestServerCard(
            server: hottestServer,
            highlighted: overview.hasHighLoad,
            onTap: () => onOpenServer(hottestServer),
          ),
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
          for (final server in snapshot.servers.take(5)) ...<Widget>[
            ServerListCard(server: server, onTap: () => onOpenServer(server)),
            const SizedBox(height: 10),
          ],
      ],
    );
  }

  String _greetingName({
    required String displayName,
    required String username,
    required String email,
  }) {
    final name = displayName.trim();
    if (name.isNotEmpty) return name;
    final user = username.trim();
    if (user.isNotEmpty) return user;
    final address = email.trim();
    if (address.isNotEmpty) return address;
    return 'there';
  }
}
