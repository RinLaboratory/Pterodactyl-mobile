import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pterodactyl_mobile/src/features/components/navigation/dashboard/tabs/dashboard_tab_title.dart';
import 'package:pterodactyl_mobile/src/features/components/providers/app_surface.dart';
import 'package:pterodactyl_mobile/src/features/dashboard/dashboard_service.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 92,
            child: Text(
              label,
              style: theme.textTheme.small.copyWith(
                color: colors.mutedForeground,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.small.copyWith(color: colors.foreground),
            ),
          ),
        ],
      ),
    );
  }
}

class AccountTab extends StatelessWidget {
  const AccountTab({super.key, required this.snapshot, required this.onLogout});

  final DashboardSnapshot snapshot;
  final Future<void> Function() onLogout;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    final account = snapshot.activeAccount.account;
    final panel = snapshot.activeAccount.panel;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const DashboardTabTitle('Cuenta'),
        const SizedBox(height: 18),
        AppSurface(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: colors.secondary,
                    foregroundColor: colors.primary,
                    child: const Icon(Icons.person_outline),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          account.displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.h3.copyWith(
                            color: colors.foreground,
                          ),
                        ),
                        Text(
                          account.email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.muted.copyWith(
                            color: colors.mutedForeground,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _InfoRow(label: 'Panel', value: panel.baseUrl),
              _InfoRow(label: 'Username', value: account.username),
              _InfoRow(
                label: 'Role',
                value: account.isAdmin ? 'Admin' : 'Client',
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: <Widget>[
                  ShadButton(
                    onPressed: () => context.push('/accounts'),
                    child: const Text('Account manager'),
                  ),
                  ShadButton.outline(
                    onPressed: () => context.go('/login'),
                    child: const Text('Agregar cuenta'),
                  ),
                  ShadButton.destructive(
                    onPressed: onLogout,
                    child: const Text('Salir'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
