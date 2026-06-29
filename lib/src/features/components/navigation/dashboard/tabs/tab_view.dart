import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pterodactyl_mobile/src/features/components/custom/top_bar.dart';
import 'package:pterodactyl_mobile/src/features/components/navigation/dashboard/tabs/account.dart';
import 'package:pterodactyl_mobile/src/features/components/navigation/dashboard/tabs/home.dart';
import 'package:pterodactyl_mobile/src/features/components/navigation/dashboard/tabs/notifications.dart';
import 'package:pterodactyl_mobile/src/features/components/navigation/dashboard/tabs/server_list.dart';
import 'package:pterodactyl_mobile/src/features/dashboard/dashboard_service.dart';
import 'package:pterodactyl_mobile/src/features/dashboard/presentation/dashboard_metrics.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({
    required this.snapshot,
    required this.onReload,
    required this.onLogout,
  });

  final DashboardSnapshot snapshot;
  final Future<void> Function() onReload;
  final Future<void> Function() onLogout;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    return AppTopBar(
      title: snapshot.activeAccount.panel.displayName,
      subtitle:
          '${snapshot.activeAccount.account.displayName} - ${snapshot.activeAccount.account.email}',
      actions: <Widget>[
        ShadIconButton.outline(
          icon: const Icon(Icons.refresh),
          onPressed: onReload,
        ),
        ShadIconButton.outline(
          icon: const Icon(Icons.person_add_alt_1),
          onPressed: () => context.go('/login'),
        ),
        ShadIconButton.ghost(
          icon: Icon(Icons.logout, color: colors.destructive),
          onPressed: onLogout,
        ),
      ],
    );
  }
}

class DashboardTabView extends StatelessWidget {
  const DashboardTabView({
    super.key,
    required this.snapshot,
    required this.selectedTab,
    required this.onSelectTab,
    required this.onReload,
    required this.onLogout,
  });

  final DashboardSnapshot snapshot;
  final int selectedTab;
  final ValueChanged<int> onSelectTab;
  final Future<void> Function() onReload;
  final Future<void> Function() onLogout;

  @override
  Widget build(BuildContext context) {
    final overview = buildDashboardOverview(snapshot.servers);
    final content = switch (selectedTab) {
      0 => HomeTab(
        snapshot: snapshot,
        overview: overview,
        onShowAllServers: () => onSelectTab(1),
      ),
      1 => ServerListTab(snapshot: snapshot),
      2 => const NotificationsTab(),
      _ => AccountTab(snapshot: snapshot, onLogout: onLogout),
    };

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      children: <Widget>[
        _DashboardHeader(
          snapshot: snapshot,
          onReload: onReload,
          onLogout: onLogout,
        ),
        const SizedBox(height: 14),
        content,
      ],
    );
  }
}
