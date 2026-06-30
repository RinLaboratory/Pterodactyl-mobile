import 'package:flutter/material.dart';
import 'package:pterodactyl_mobile/src/features/components/custom/dashboard/server_list_card.dart';
import 'package:pterodactyl_mobile/src/features/components/custom/empty_state.dart';
import 'package:pterodactyl_mobile/src/features/components/navigation/dashboard/tabs/dashboard_tab_title.dart';
import 'package:pterodactyl_mobile/src/features/dashboard/dashboard_service.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/models/dashboard_server.dart';

class ServerListTab extends StatelessWidget {
  const ServerListTab({
    super.key,
    required this.snapshot,
    required this.onOpenServer,
  });

  final DashboardSnapshot snapshot;
  final ValueChanged<DashboardServer> onOpenServer;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const DashboardTabTitle('Listado de servidores'),
        const SizedBox(height: 18),
        if (snapshot.servers.isEmpty)
          const AppEmptyState(
            icon: Icons.storage_outlined,
            title: 'Sin servidores',
            message: 'Esta cuenta no tiene servidores visibles.',
          )
        else
          for (final server in snapshot.servers) ...<Widget>[
            ServerListCard(server: server, onTap: () => onOpenServer(server)),
            const SizedBox(height: 10),
          ],
      ],
    );
  }
}
