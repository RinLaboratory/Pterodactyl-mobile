import 'package:flutter/material.dart';
import 'package:pterodactyl_mobile/src/features/components/navigation/dashboard/tabs/account.dart';
import 'package:pterodactyl_mobile/src/features/components/navigation/dashboard/tabs/home.dart';
import 'package:pterodactyl_mobile/src/features/components/navigation/dashboard/tabs/notifications.dart';
import 'package:pterodactyl_mobile/src/features/components/navigation/dashboard/tabs/server_list.dart';
import 'package:pterodactyl_mobile/src/features/dashboard/dashboard_service.dart';
import 'package:pterodactyl_mobile/src/features/dashboard/presentation/dashboard_metrics.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/models/dashboard_server.dart';

class DashboardTabView extends StatelessWidget {
  const DashboardTabView({
    super.key,
    required this.snapshot,
    required this.selectedTab,
    required this.onSelectTab,
    required this.onOpenServer,
    required this.onLogout,
  });

  final DashboardSnapshot snapshot;
  final int selectedTab;
  final ValueChanged<int> onSelectTab;
  final ValueChanged<DashboardServer> onOpenServer;
  final Future<void> Function() onLogout;

  @override
  Widget build(BuildContext context) {
    final overview = buildDashboardOverview(snapshot.servers);
    final content = switch (selectedTab) {
      0 => HomeTab(
        snapshot: snapshot,
        overview: overview,
        onShowAllServers: () => onSelectTab(1),
        onOpenServer: onOpenServer,
      ),
      1 => ServerListTab(snapshot: snapshot, onOpenServer: onOpenServer),
      2 => const NotificationsTab(),
      _ => AccountTab(snapshot: snapshot, onLogout: onLogout),
    };

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 20),
      children: <Widget>[content],
    );
  }
}
