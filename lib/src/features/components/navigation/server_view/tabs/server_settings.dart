import 'package:flutter/material.dart';
import 'package:pterodactyl_mobile/src/features/components/custom/server_view/server_settings_card.dart';

class ServerSettingsTab extends StatelessWidget {
  const ServerSettingsTab({super.key});

  @override
  Widget build(BuildContext context) {
    const items = <_SettingsItem>[
      _SettingsItem(Icons.storage_outlined, 'Databases'),
      _SettingsItem(Icons.schedule_outlined, 'Schedules'),
      _SettingsItem(Icons.group_outlined, 'Users'),
      _SettingsItem(Icons.history_outlined, 'Backups'),
      _SettingsItem(Icons.hub_outlined, 'Network'),
      _SettingsItem(Icons.power_settings_new, 'Startup'),
      _SettingsItem(Icons.tune_outlined, 'Settings'),
      _SettingsItem(Icons.list_alt_outlined, 'Activity logs'),
    ];

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
      itemBuilder: (context, index) {
        final item = items[index];
        return ServerSettingsCard(icon: item.icon, title: item.title);
      },
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemCount: items.length,
    );
  }
}

class _SettingsItem {
  const _SettingsItem(this.icon, this.title);

  final IconData icon;
  final String title;
}
