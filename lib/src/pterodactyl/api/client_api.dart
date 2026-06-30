import '../../core/http/panel_http_client.dart';
import '../models/client_server.dart';
import '../models/client_account.dart';
import '../models/json_types.dart';
import '../models/server_file_object.dart';
import '../models/websocket_credentials.dart';
import '../models/server_stats.dart';

enum ClientServerListType {
  adminAll('admin-all');

  const ClientServerListType(this.queryValue);

  final String queryValue;
}

class ClientApi {
  const ClientApi(this._client);

  final PanelHttpClient _client;

  Future<List<ClientServer>> listServers({
    String? include,
    int? perPage,
    ClientServerListType? type,
    Map<String, String>? filters,
  }) {
    return _client.request<List<ClientServer>>(
      method: 'GET',
      path: '/api/client',
      query: <String, Object?>{
        'include': ?include,
        'per_page': ?perPage,
        'type': ?type?.queryValue,
        ...?filters?.map((key, value) => MapEntry('filter[$key]', value)),
      },
      parse: (data, _) => fractalList(data, ClientServer.fromJson),
    );
  }

  Future<JsonMap> getPermissions() {
    return _json(method: 'GET', path: '/api/client/permissions');
  }

  Future<ClientAccount> getAccount() {
    return _client.request<ClientAccount>(
      method: 'GET',
      path: '/api/client/account',
      parse: (data, _) => ClientAccount.fromJson(asJsonMap(data)),
    );
  }

  Future<JsonMap> getTwoFactorSetup() {
    return _json(method: 'GET', path: '/api/client/account/two-factor');
  }

  Future<JsonMap> enableTwoFactor({
    required String code,
    required String password,
  }) {
    return _json(
      method: 'POST',
      path: '/api/client/account/two-factor',
      body: <String, Object?>{'code': code, 'password': password},
    );
  }

  Future<void> disableTwoFactor({required String password}) {
    return _empty(
      method: 'POST',
      path: '/api/client/account/two-factor/disable',
      body: <String, Object?>{'password': password},
    );
  }

  Future<void> updateEmail({required String email, required String password}) {
    return _empty(
      method: 'PUT',
      path: '/api/client/account/email',
      body: <String, Object?>{'email': email, 'password': password},
    );
  }

  Future<void> updatePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) {
    return _empty(
      method: 'PUT',
      path: '/api/client/account/password',
      body: <String, Object?>{
        'current_password': currentPassword,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
    );
  }

  Future<JsonMap> getAccountActivity({String? event, int? perPage}) {
    return _json(
      method: 'GET',
      path: '/api/client/account/activity',
      query: <String, Object?>{'filter[event]': ?event, 'per_page': ?perPage},
    );
  }

  Future<JsonMap> listAccountApiKeys() {
    return _json(method: 'GET', path: '/api/client/account/api-keys');
  }

  Future<JsonMap> createAccountApiKey({
    required String description,
    List<String> allowedIps = const <String>[],
  }) {
    return _json(
      method: 'POST',
      path: '/api/client/account/api-keys',
      body: <String, Object?>{
        'description': description,
        'allowed_ips': allowedIps,
      },
    );
  }

  Future<void> revokeAccountApiKey(String identifier) {
    return _empty(
      method: 'DELETE',
      path: '/api/client/account/api-keys/$identifier',
    );
  }

  Future<JsonMap> listSshKeys() {
    return _json(method: 'GET', path: '/api/client/account/ssh-keys');
  }

  Future<JsonMap> addSshKey({required String name, required String publicKey}) {
    return _json(
      method: 'POST',
      path: '/api/client/account/ssh-keys',
      body: <String, Object?>{'name': name, 'public_key': publicKey},
    );
  }

  Future<void> removeSshKey(String fingerprint) {
    return _empty(
      method: 'POST',
      path: '/api/client/account/ssh-keys/remove',
      body: <String, Object?>{'fingerprint': fingerprint},
    );
  }

  Future<ClientServer> getServer(String server, {String? include}) {
    return _client.request<ClientServer>(
      method: 'GET',
      path: '/api/client/servers/$server',
      query: <String, Object?>{'include': ?include},
      parse: (data, _) => ClientServer.fromJson(fractalAttributes(data)),
    );
  }

  Future<WebsocketCredentials> getWebsocketCredentials(String server) {
    return _client.request<WebsocketCredentials>(
      method: 'GET',
      path: '/api/client/servers/$server/websocket',
      parse: (data, _) => WebsocketCredentials.fromJson(asJsonMap(data)),
    );
  }

  Future<ServerStats> getServerResources(String server) {
    return _client.request<ServerStats>(
      method: 'GET',
      path: '/api/client/servers/$server/resources',
      parse: (data, _) => ServerStats.fromJson(asJsonMap(data)),
    );
  }

  Future<JsonMap> getServerActivity(
    String server, {
    String? event,
    int? perPage,
  }) {
    return _json(
      method: 'GET',
      path: '/api/client/servers/$server/activity',
      query: <String, Object?>{'filter[event]': ?event, 'per_page': ?perPage},
    );
  }

  Future<void> sendCommand(String server, String command) {
    return _empty(
      method: 'POST',
      path: '/api/client/servers/$server/command',
      body: <String, Object?>{'command': command},
    );
  }

  Future<void> sendPowerSignal(String server, String signal) {
    return _empty(
      method: 'POST',
      path: '/api/client/servers/$server/power',
      body: <String, Object?>{'signal': signal},
    );
  }

  Future<JsonMap> listDatabases(String server, {bool includePassword = false}) {
    return _json(
      method: 'GET',
      path: '/api/client/servers/$server/databases',
      query: <String, Object?>{if (includePassword) 'include': 'password'},
    );
  }

  Future<JsonMap> createDatabase(
    String server, {
    required String database,
    required String remote,
  }) {
    return _json(
      method: 'POST',
      path: '/api/client/servers/$server/databases',
      body: <String, Object?>{'database': database, 'remote': remote},
    );
  }

  Future<JsonMap> rotateDatabasePassword(String server, String database) {
    return _json(
      method: 'POST',
      path: '/api/client/servers/$server/databases/$database/rotate-password',
    );
  }

  Future<void> deleteDatabase(String server, String database) {
    return _empty(
      method: 'DELETE',
      path: '/api/client/servers/$server/databases/$database',
    );
  }

  Future<List<ServerFileObject>> listFiles(
    String server, {
    required String directory,
  }) {
    return _client.request<List<ServerFileObject>>(
      method: 'GET',
      path: '/api/client/servers/$server/files/list',
      query: <String, Object?>{'directory': directory},
      parse: (data, _) => fractalList(data, ServerFileObject.fromJson),
    );
  }

  Future<String> readFile(String server, {required String file}) {
    return _client.request<String>(
      method: 'GET',
      path: '/api/client/servers/$server/files/contents',
      query: <String, Object?>{'file': file},
      responseKind: HttpResponseKind.text,
      parse: (data, _) => data?.toString() ?? '',
    );
  }

  Future<Uri> getFileDownloadUrl(String server, {required String file}) {
    return _client.request<Uri>(
      method: 'GET',
      path: '/api/client/servers/$server/files/download',
      query: <String, Object?>{'file': file},
      parse: (data, _) => _signedUrl(data),
    );
  }

  Future<Uri> getFileUploadUrl(String server) {
    return _client.request<Uri>(
      method: 'GET',
      path: '/api/client/servers/$server/files/upload',
      parse: (data, _) => _signedUrl(data),
    );
  }

  Future<void> renameFiles(
    String server, {
    required String root,
    required List<Map<String, String>> files,
  }) {
    return _empty(
      method: 'PUT',
      path: '/api/client/servers/$server/files/rename',
      body: <String, Object?>{'root': root, 'files': files},
    );
  }

  Future<void> copyFile(String server, {required String location}) {
    return _empty(
      method: 'POST',
      path: '/api/client/servers/$server/files/copy',
      body: <String, Object?>{'location': location},
    );
  }

  Future<void> writeFile(
    String server, {
    required String file,
    required String contents,
  }) {
    return _empty(
      method: 'POST',
      path: '/api/client/servers/$server/files/write',
      query: <String, Object?>{'file': file},
      body: contents,
      headers: const <String, String>{'Content-Type': 'text/plain'},
      responseKind: HttpResponseKind.text,
    );
  }

  Future<ServerFileObject> compressFiles(
    String server, {
    required String root,
    required List<String> files,
  }) {
    return _client.request<ServerFileObject>(
      method: 'POST',
      path: '/api/client/servers/$server/files/compress',
      body: <String, Object?>{'root': root, 'files': files},
      parse: (data, _) => ServerFileObject.fromJson(fractalAttributes(data)),
    );
  }

  Future<void> decompressFile(
    String server, {
    required String root,
    required String file,
  }) {
    return _empty(
      method: 'POST',
      path: '/api/client/servers/$server/files/decompress',
      body: <String, Object?>{'root': root, 'file': file},
    );
  }

  Future<void> deleteFiles(
    String server, {
    required String root,
    required List<String> files,
  }) {
    return _empty(
      method: 'POST',
      path: '/api/client/servers/$server/files/delete',
      body: <String, Object?>{'root': root, 'files': files},
    );
  }

  Future<JsonMap> createFolder(
    String server, {
    required String root,
    required String name,
  }) {
    return _json(
      method: 'POST',
      path: '/api/client/servers/$server/files/create-folder',
      body: <String, Object?>{'root': root, 'name': name},
    );
  }

  Future<JsonMap> pullFile(
    String server, {
    required String url,
    required String directory,
    String? filename,
    bool useHeader = false,
    bool foreground = false,
  }) {
    return _json(
      method: 'POST',
      path: '/api/client/servers/$server/files/pull',
      body: <String, Object?>{
        'url': url,
        'directory': directory,
        'filename': ?filename,
        'use_header': useHeader,
        'foreground': foreground,
      },
    );
  }

  Future<JsonMap> listSchedules(String server) {
    return _json(method: 'GET', path: '/api/client/servers/$server/schedules');
  }

  Future<JsonMap> getSchedule(String server, int schedule) {
    return _json(
      method: 'GET',
      path: '/api/client/servers/$server/schedules/$schedule',
    );
  }

  Future<JsonMap> createSchedule(String server, JsonMap body) {
    return _json(
      method: 'POST',
      path: '/api/client/servers/$server/schedules',
      body: body,
    );
  }

  Future<JsonMap> updateSchedule(String server, int schedule, JsonMap body) {
    return _json(
      method: 'POST',
      path: '/api/client/servers/$server/schedules/$schedule',
      body: body,
    );
  }

  Future<void> deleteSchedule(String server, int schedule) {
    return _empty(
      method: 'DELETE',
      path: '/api/client/servers/$server/schedules/$schedule',
    );
  }

  Future<JsonMap> listBackups(String server) {
    return _json(method: 'GET', path: '/api/client/servers/$server/backups');
  }

  Future<JsonMap> createBackup(String server, JsonMap body) {
    return _json(
      method: 'POST',
      path: '/api/client/servers/$server/backups',
      body: body,
    );
  }

  Future<JsonMap> getBackup(String server, String backup) {
    return _json(
      method: 'GET',
      path: '/api/client/servers/$server/backups/$backup',
    );
  }

  Future<JsonMap> getBackupDownloadUrl(String server, String backup) {
    return _json(
      method: 'GET',
      path: '/api/client/servers/$server/backups/$backup/download',
    );
  }

  Future<void> restoreBackup(
    String server,
    String backup, {
    bool truncate = false,
  }) {
    return _empty(
      method: 'POST',
      path: '/api/client/servers/$server/backups/$backup/restore',
      body: <String, Object?>{'truncate': truncate},
    );
  }

  Future<void> deleteBackup(String server, String backup) {
    return _empty(
      method: 'DELETE',
      path: '/api/client/servers/$server/backups/$backup',
    );
  }

  Future<JsonMap> listNetworkAllocations(String server) {
    return _json(
      method: 'GET',
      path: '/api/client/servers/$server/network/allocations',
    );
  }

  Future<JsonMap> createNetworkAllocation(String server) {
    return _json(
      method: 'POST',
      path: '/api/client/servers/$server/network/allocations',
    );
  }

  Future<void> updateNetworkAllocation(
    String server,
    int allocation, {
    String? notes,
  }) {
    return _empty(
      method: 'POST',
      path: '/api/client/servers/$server/network/allocations/$allocation',
      body: <String, Object?>{'notes': notes},
    );
  }

  Future<void> setPrimaryAllocation(String server, int allocation) {
    return _empty(
      method: 'POST',
      path:
          '/api/client/servers/$server/network/allocations/$allocation/primary',
    );
  }

  Future<void> deleteNetworkAllocation(String server, int allocation) {
    return _empty(
      method: 'DELETE',
      path: '/api/client/servers/$server/network/allocations/$allocation',
    );
  }

  Uri _signedUrl(Object? data) {
    final attributes = fractalAttributes(data);
    return Uri.parse(attributes['url']?.toString() ?? '');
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
    Map<String, Object?>? query,
    Object? body,
    Map<String, String>? headers,
    HttpResponseKind responseKind = HttpResponseKind.empty,
  }) {
    return _client.request<void>(
      method: method,
      path: path,
      query: query,
      body: body,
      headers: headers,
      responseKind: responseKind,
      parse: (_, _) {},
    );
  }
}
