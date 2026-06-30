import 'package:flutter/material.dart';
import 'package:pterodactyl_mobile/src/features/components/navigation/server_view/server_view_navigation.dart';
import 'package:pterodactyl_mobile/src/features/server_view/models/server_view_models.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class ServerViewShell extends StatelessWidget {
  const ServerViewShell({
    super.key,
    required this.serverName,
    required this.selectedTab,
    required this.onBack,
    required this.onTabSelected,
    required this.child,
  });

  final String serverName;
  final ServerViewTab selectedTab;
  final VoidCallback onBack;
  final ValueChanged<ServerViewTab> onTabSelected;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        _ServerViewHeader(serverName: serverName, onBack: onBack),
        Expanded(child: child),
        ServerViewNavigation(
          selectedTab: selectedTab,
          onSelected: onTabSelected,
        ),
      ],
    );
  }
}

class _ServerViewHeader extends StatelessWidget {
  const _ServerViewHeader({required this.serverName, required this.onBack});

  final String serverName;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    return Container(
      decoration: BoxDecoration(color: colors.card),
      padding: const EdgeInsets.fromLTRB(4, 8, 12, 8),
      child: Row(
        children: <Widget>[
          Tooltip(
            message: 'Back',
            child: IconButton(
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back),
              color: colors.foreground,
            ),
          ),
          const SizedBox(width: 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  serverName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.h4.copyWith(color: colors.foreground),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
