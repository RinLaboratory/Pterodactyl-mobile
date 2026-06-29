import 'package:flutter/material.dart';
import 'package:pterodactyl_mobile/src/core/theme/app_theme.dart';
import 'package:pterodactyl_mobile/src/features/components/custom/status_badge.dart';
import 'package:pterodactyl_mobile/src/features/components/providers/app_surface.dart';
import 'package:pterodactyl_mobile/src/features/credentials/models/account_profile.dart';
import 'package:pterodactyl_mobile/src/features/credentials/models/panel_profile.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import './account_action.dart';

class AccountCard extends StatelessWidget {
  const AccountCard({
    super.key,
    required this.account,
    required this.panel,
    required this.selected,
    required this.active,
    required this.busy,
    required this.onSelected,
    required this.onAction,
  });

  final AccountProfile account;
  final PanelProfile? panel;
  final bool selected;
  final bool active;
  final bool busy;
  final VoidCallback onSelected;
  final ValueChanged<AccountAction> onAction;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    return AppSurface(
      onTap: busy ? null : onSelected,
      borderColor: selected ? colors.primary : colors.border,
      color: selected ? colors.secondary.withValues(alpha: .55) : colors.card,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          CircleAvatar(
            radius: 22,
            backgroundColor: colors.secondary,
            foregroundColor: colors.primary,
            child: const Icon(Icons.person_outline),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        account.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.h4.copyWith(
                          color: colors.foreground,
                        ),
                      ),
                    ),
                    if (active)
                      StatusBadge(label: 'Activo', color: colors.online),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  account.email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.small.copyWith(
                    color: colors.foreground,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  panel?.baseUrl ?? account.panelId,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.muted.copyWith(
                    color: colors.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          PopupMenuButton<AccountAction>(
            enabled: !busy,
            tooltip: 'Opciones',
            color: colors.popover,
            icon: Icon(Icons.more_vert, color: colors.foreground),
            onSelected: onAction,
            itemBuilder: (context) => const <PopupMenuEntry<AccountAction>>[
              PopupMenuItem<AccountAction>(
                value: AccountAction.updateCredentials,
                child: Text('Actualizar credenciales'),
              ),
              PopupMenuItem<AccountAction>(
                value: AccountAction.deleteAccount,
                child: Text('Eliminar cuenta'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
