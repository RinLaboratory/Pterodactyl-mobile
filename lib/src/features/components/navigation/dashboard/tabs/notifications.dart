import 'package:flutter/material.dart';
import 'package:pterodactyl_mobile/src/features/components/custom/empty_state.dart';
import 'package:pterodactyl_mobile/src/features/components/navigation/dashboard/tabs/dashboard_tab_title.dart';

class NotificationsTab extends StatelessWidget {
  const NotificationsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        DashboardTabTitle('Notificaciones'),
        SizedBox(height: 18),
        AppEmptyState(
          icon: Icons.notifications_none_outlined,
          title: 'Sin notificaciones',
          message: 'No hay eventos para mostrar.',
        ),
      ],
    );
  }
}
