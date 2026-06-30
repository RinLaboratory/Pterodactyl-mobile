import 'package:flutter/material.dart';
import 'package:pterodactyl_mobile/src/features/server_view/models/server_view_models.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class ServerViewNavigation extends StatelessWidget {
  const ServerViewNavigation({
    super.key,
    required this.selectedTab,
    required this.onSelected,
  });

  final ServerViewTab selectedTab;
  final ValueChanged<ServerViewTab> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: colors.card,
        border: Border(top: BorderSide(color: colors.border)),
      ),
      child: NavigationBar(
        selectedIndex: selectedTab.index,
        onDestinationSelected: (index) {
          onSelected(ServerViewTab.values[index]);
        },
        backgroundColor: colors.card,
        indicatorColor: colors.secondary,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.terminal_outlined),
            selectedIcon: Icon(Icons.terminal),
            label: 'Console',
          ),
          NavigationDestination(
            icon: Icon(Icons.show_chart_outlined),
            selectedIcon: Icon(Icons.show_chart),
            label: 'Stats',
          ),
          NavigationDestination(
            icon: Icon(Icons.folder_outlined),
            selectedIcon: Icon(Icons.folder),
            label: 'Files',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
