import 'package:flutter/material.dart';
import 'package:pterodactyl_mobile/src/features/components/custom/empty_state.dart';

class NotificationsTab extends StatelessWidget {
  const NotificationsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppEmptyState(
      icon: Icons.notifications_none_outlined,
      title: 'Sin notificaciones',
      message: 'No hay eventos para mostrar.',
    );
  }
}
