import '../../core/http/panel_http_client.dart';
import '../models/json_types.dart';

class ApplicationApi {
  const ApplicationApi(this._client);

  final PanelHttpClient _client;

  Future<JsonMap> listUsers({String? include, int? perPage}) {
    return _json(
      method: 'GET',
      path: '/api/application/users',
      query: <String, Object?>{
        if (include != null) 'include': include,
        if (perPage != null) 'per_page': perPage,
      },
    );
  }

  Future<JsonMap> getUser(int userId, {String? include}) {
    return _json(
      method: 'GET',
      path: '/api/application/users/$userId',
      query: <String, Object?>{if (include != null) 'include': include},
    );
  }

  Future<JsonMap> createUser(JsonMap body) {
    return _json(method: 'POST', path: '/api/application/users', body: body);
  }

  Future<JsonMap> updateUser(int userId, JsonMap body) {
    return _json(
      method: 'PATCH',
      path: '/api/application/users/$userId',
      body: body,
    );
  }

  Future<void> deleteUser(int userId) {
    return _empty(method: 'DELETE', path: '/api/application/users/$userId');
  }

  Future<JsonMap> listLocations({String? include}) {
    return _json(
      method: 'GET',
      path: '/api/application/locations',
      query: <String, Object?>{if (include != null) 'include': include},
    );
  }

  Future<JsonMap> getLocation(int locationId, {String? include}) {
    return _json(
      method: 'GET',
      path: '/api/application/locations/$locationId',
      query: <String, Object?>{if (include != null) 'include': include},
    );
  }

  Future<JsonMap> createLocation(JsonMap body) {
    return _json(method: 'POST', path: '/api/application/locations', body: body);
  }

  Future<JsonMap> updateLocation(int locationId, JsonMap body) {
    return _json(
      method: 'PATCH',
      path: '/api/application/locations/$locationId',
      body: body,
    );
  }

  Future<void> deleteLocation(int locationId) {
    return _empty(method: 'DELETE', path: '/api/application/locations/$locationId');
  }

  Future<JsonMap> listNodes({String? include}) {
    return _json(
      method: 'GET',
      path: '/api/application/nodes',
      query: <String, Object?>{if (include != null) 'include': include},
    );
  }

  Future<JsonMap> getNode(int nodeId, {String? include}) {
    return _json(
      method: 'GET',
      path: '/api/application/nodes/$nodeId',
      query: <String, Object?>{if (include != null) 'include': include},
    );
  }

  Future<JsonMap> getNodeConfiguration(int nodeId) {
    return _json(method: 'GET', path: '/api/application/nodes/$nodeId/configuration');
  }

  Future<JsonMap> createNode(JsonMap body) {
    return _json(method: 'POST', path: '/api/application/nodes', body: body);
  }

  Future<JsonMap> updateNode(int nodeId, JsonMap body) {
    return _json(
      method: 'PATCH',
      path: '/api/application/nodes/$nodeId',
      body: body,
    );
  }

  Future<void> deleteNode(int nodeId) {
    return _empty(method: 'DELETE', path: '/api/application/nodes/$nodeId');
  }

  Future<JsonMap> listAllocations(int nodeId, {String? include}) {
    return _json(
      method: 'GET',
      path: '/api/application/nodes/$nodeId/allocations',
      query: <String, Object?>{if (include != null) 'include': include},
    );
  }

  Future<JsonMap> createAllocations(int nodeId, JsonMap body) {
    return _json(
      method: 'POST',
      path: '/api/application/nodes/$nodeId/allocations',
      body: body,
    );
  }

  Future<void> deleteAllocation(int nodeId, int allocationId) {
    return _empty(
      method: 'DELETE',
      path: '/api/application/nodes/$nodeId/allocations/$allocationId',
    );
  }

  Future<JsonMap> listServers({String? include, int? perPage}) {
    return _json(
      method: 'GET',
      path: '/api/application/servers',
      query: <String, Object?>{
        if (include != null) 'include': include,
        if (perPage != null) 'per_page': perPage,
      },
    );
  }

  Future<JsonMap> getServer(int serverId, {String? include}) {
    return _json(
      method: 'GET',
      path: '/api/application/servers/$serverId',
      query: <String, Object?>{if (include != null) 'include': include},
    );
  }

  Future<JsonMap> getServerExternal(String externalId, {String? include}) {
    return _json(
      method: 'GET',
      path: '/api/application/servers/external/$externalId',
      query: <String, Object?>{if (include != null) 'include': include},
    );
  }

  Future<JsonMap> createServer(JsonMap body) {
    return _json(method: 'POST', path: '/api/application/servers', body: body);
  }

  Future<JsonMap> updateServerDetails(int serverId, JsonMap body) {
    return _json(
      method: 'PATCH',
      path: '/api/application/servers/$serverId/details',
      body: body,
    );
  }

  Future<JsonMap> updateServerBuild(int serverId, JsonMap body) {
    return _json(
      method: 'PATCH',
      path: '/api/application/servers/$serverId/build',
      body: body,
    );
  }

  Future<JsonMap> updateServerStartup(int serverId, JsonMap body) {
    return _json(
      method: 'PATCH',
      path: '/api/application/servers/$serverId/startup',
      body: body,
    );
  }

  Future<void> suspendServer(int serverId) {
    return _empty(method: 'POST', path: '/api/application/servers/$serverId/suspend');
  }

  Future<void> unsuspendServer(int serverId) {
    return _empty(method: 'POST', path: '/api/application/servers/$serverId/unsuspend');
  }

  Future<void> reinstallServer(int serverId) {
    return _empty(method: 'POST', path: '/api/application/servers/$serverId/reinstall');
  }

  Future<void> deleteServer(int serverId, {bool force = false}) {
    final suffix = force ? '/force' : '';
    return _empty(method: 'DELETE', path: '/api/application/servers/$serverId$suffix');
  }

  Future<JsonMap> listServerDatabases(int serverId) {
    return _json(method: 'GET', path: '/api/application/servers/$serverId/databases');
  }

  Future<JsonMap> getServerDatabase(int serverId, int databaseId) {
    return _json(
      method: 'GET',
      path: '/api/application/servers/$serverId/databases/$databaseId',
    );
  }

  Future<JsonMap> createServerDatabase(int serverId, JsonMap body) {
    return _json(
      method: 'POST',
      path: '/api/application/servers/$serverId/databases',
      body: body,
    );
  }

  Future<JsonMap> resetServerDatabasePassword(int serverId, int databaseId) {
    return _json(
      method: 'POST',
      path: '/api/application/servers/$serverId/databases/$databaseId/reset-password',
    );
  }

  Future<void> deleteServerDatabase(int serverId, int databaseId) {
    return _empty(
      method: 'DELETE',
      path: '/api/application/servers/$serverId/databases/$databaseId',
    );
  }

  Future<JsonMap> listDatabaseHosts({String? include}) {
    return _json(
      method: 'GET',
      path: '/api/application/databases',
      query: <String, Object?>{if (include != null) 'include': include},
    );
  }

  Future<JsonMap> getDatabaseHost(int hostId, {String? include}) {
    return _json(
      method: 'GET',
      path: '/api/application/databases/$hostId',
      query: <String, Object?>{if (include != null) 'include': include},
    );
  }

  Future<JsonMap> createDatabaseHost(JsonMap body) {
    return _json(method: 'POST', path: '/api/application/databases', body: body);
  }

  Future<JsonMap> updateDatabaseHost(int hostId, JsonMap body) {
    return _json(
      method: 'PATCH',
      path: '/api/application/databases/$hostId',
      body: body,
    );
  }

  Future<void> deleteDatabaseHost(int hostId) {
    return _empty(method: 'DELETE', path: '/api/application/databases/$hostId');
  }

  Future<JsonMap> listNests({String? include}) {
    return _json(
      method: 'GET',
      path: '/api/application/nests',
      query: <String, Object?>{if (include != null) 'include': include},
    );
  }

  Future<JsonMap> getNest(int nestId, {String? include}) {
    return _json(
      method: 'GET',
      path: '/api/application/nests/$nestId',
      query: <String, Object?>{if (include != null) 'include': include},
    );
  }

  Future<JsonMap> listEggs(int nestId, {String? include}) {
    return _json(
      method: 'GET',
      path: '/api/application/nests/$nestId/eggs',
      query: <String, Object?>{if (include != null) 'include': include},
    );
  }

  Future<JsonMap> getEgg(int nestId, int eggId, {String? include}) {
    return _json(
      method: 'GET',
      path: '/api/application/nests/$nestId/eggs/$eggId',
      query: <String, Object?>{if (include != null) 'include': include},
    );
  }

  Future<JsonMap> _json({
    required String method,
    required String path,
    Map<String, Object?>? query,
    Object? body,
  }) {
    return _client.request<JsonMap>(
      method: method,
      path: path,
      query: query,
      body: body,
      parse: (data, _) => asJsonMap(data),
    );
  }

  Future<void> _empty({
    required String method,
    required String path,
    Object? body,
  }) {
    return _client.request<void>(
      method: method,
      path: path,
      body: body,
      responseKind: HttpResponseKind.empty,
      parse: (_, __) {},
    );
  }
}
