import '../../core/http/panel_http_client.dart';
import '../../core/http/secure_cookie_store.dart';
import '../../pterodactyl/api/client_api.dart';
import '../../pterodactyl/models/client_models.dart';
import '../credentials/models/credential_models.dart';

class DashboardServer {
  const DashboardServer({
    required this.server,
    this.stats,
    this.statsError,
  });

  final ClientServer server;
  final ServerStats? stats;
  final Object? statsError;
}

class DashboardSnapshot {
  const DashboardSnapshot({
    required this.activeAccount,
    required this.servers,
  });

  final ActiveAccount activeAccount;
  final List<DashboardServer> servers;
}

class DashboardService {
  const DashboardService(this._cookieStore);

  final SecureCookieStore _cookieStore;

  Future<DashboardSnapshot> load(ActiveAccount activeAccount) async {
    final client = PanelHttpClient(
      profileId: activeAccount.profileId,
      baseUri: activeAccount.baseUri,
      cookieStore: _cookieStore,
    );
    final api = ClientApi(client);
    final servers = await api.listServers(include: 'allocations');
    final dashboardServers = await _loadStats(api, servers);

    return DashboardSnapshot(
      activeAccount: activeAccount,
      servers: dashboardServers,
    );
  }

  Future<List<DashboardServer>> _loadStats(
    ClientApi api,
    List<ClientServer> servers,
  ) async {
    final result = <DashboardServer>[];
    var index = 0;

    while (index < servers.length) {
      final batch = servers.skip(index).take(4).toList();
      final batchStats = await Future.wait(
        batch.map((server) async {
          try {
            final stats = await api.getServerResources(server.identifier);
            return DashboardServer(server: server, stats: stats);
          } on Object catch (error) {
            return DashboardServer(server: server, statsError: error);
          }
        }),
      );
      result.addAll(batchStats);
      index += batch.length;
    }

    return result;
  }
}
