import 'package:pterodactyl_mobile/src/core/errors/app_exception.dart';
import 'package:pterodactyl_mobile/src/core/http/panel_http_client.dart';
import 'package:pterodactyl_mobile/src/core/http/secure_cookie_store.dart';
import 'package:pterodactyl_mobile/src/features/credentials/models/active_account.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/api/client_api.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/models/dashboard_server.dart';

class DashboardSnapshot {
  const DashboardSnapshot({required this.activeAccount, required this.servers});

  final ActiveAccount activeAccount;
  final List<DashboardServer> servers;
}

class DashboardService {
  const DashboardService(this._cookieStore);

  final SecureCookieStore _cookieStore;

  Future<DashboardSnapshot> load(ActiveAccount activeAccount) async {
    final api = _apiFor(activeAccount);
    final servers = await api.listServers(
      include: 'allocations',
      type: activeAccount.account.isAdmin
          ? ClientServerListType.adminAll
          : null,
    );
    final dashboardServers = await _loadStats(
      api,
      servers.map((server) => DashboardServer(server: server)).toList(),
      keepPreviousStatsOnError: false,
    );

    return DashboardSnapshot(
      activeAccount: activeAccount,
      servers: dashboardServers,
    );
  }

  Future<DashboardSnapshot> refreshStats(DashboardSnapshot current) async {
    final dashboardServers = await _loadStats(
      _apiFor(current.activeAccount),
      current.servers,
      keepPreviousStatsOnError: true,
    );

    return DashboardSnapshot(
      activeAccount: current.activeAccount,
      servers: dashboardServers,
    );
  }

  Future<List<DashboardServer>> _loadStats(
    ClientApi api,
    List<DashboardServer> servers, {
    required bool keepPreviousStatsOnError,
  }) async {
    final result = <DashboardServer>[];
    var index = 0;

    while (index < servers.length) {
      final batch = servers.skip(index).take(4).toList();
      final batchStats = await Future.wait(
        batch.map((server) async {
          try {
            final stats = await api.getServerResources(
              server.server.identifier,
            );
            return DashboardServer(server: server.server, stats: stats);
          } on CloudflareAccessException {
            rethrow;
          } on PterodactylApiException catch (error) {
            if (error.isUnauthenticatedSession) rethrow;
            return DashboardServer(
              server: server.server,
              stats: keepPreviousStatsOnError ? server.stats : null,
              statsError: error,
            );
          } on Object catch (error) {
            return DashboardServer(
              server: server.server,
              stats: keepPreviousStatsOnError ? server.stats : null,
              statsError: error,
            );
          }
        }),
      );
      result.addAll(batchStats);
      index += batch.length;
    }

    return result;
  }

  ClientApi _apiFor(ActiveAccount activeAccount) {
    final client = PanelHttpClient(
      profileId: activeAccount.profileId,
      baseUri: activeAccount.baseUri,
      cookieStore: _cookieStore,
    );
    return ClientApi(client);
  }
}
