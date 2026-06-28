import '../../core/http/panel_http_client.dart';
import '../models/json_types.dart';

class RemoteApi {
  const RemoteApi(this._client);

  final PanelHttpClient _client;

  Future<JsonMap> authenticateSftp(JsonMap body) {
    return _json(method: 'POST', path: '/api/remote/sftp/auth', body: body);
  }

  Future<JsonMap> listServers() {
    return _json(method: 'GET', path: '/api/remote/servers');
  }

  Future<JsonMap> resetServerStates(JsonMap body) {
    return _json(method: 'POST', path: '/api/remote/servers/reset', body: body);
  }

  Future<JsonMap> reportActivity(JsonMap body) {
    return _json(method: 'POST', path: '/api/remote/activity', body: body);
  }

  Future<JsonMap> getServer(String uuid) {
    return _json(method: 'GET', path: '/api/remote/servers/$uuid');
  }

  Future<JsonMap> getServerInstall(String uuid) {
    return _json(method: 'GET', path: '/api/remote/servers/$uuid/install');
  }

  Future<JsonMap> updateServerInstall(String uuid, JsonMap body) {
    return _json(
      method: 'POST',
      path: '/api/remote/servers/$uuid/install',
      body: body,
    );
  }

  Future<JsonMap> reportTransferFailure(String uuid, JsonMap body) {
    return _json(
      method: 'POST',
      path: '/api/remote/servers/$uuid/transfer/failure',
      body: body,
    );
  }

  Future<JsonMap> reportTransferSuccess(String uuid, JsonMap body) {
    return _json(
      method: 'POST',
      path: '/api/remote/servers/$uuid/transfer/success',
      body: body,
    );
  }

  Future<JsonMap> getBackupUpload(String backup) {
    return _json(method: 'GET', path: '/api/remote/backups/$backup');
  }

  Future<JsonMap> updateBackupStatus(String backup, JsonMap body) {
    return _json(
      method: 'POST',
      path: '/api/remote/backups/$backup',
      body: body,
    );
  }

  Future<JsonMap> restoreBackup(String backup, JsonMap body) {
    return _json(
      method: 'POST',
      path: '/api/remote/backups/$backup/restore',
      body: body,
    );
  }

  Future<JsonMap> _json({
    required String method,
    required String path,
    Object? body,
  }) {
    return _client.request<JsonMap>(
      method: method,
      path: path,
      body: body,
      parse: (data, _) => asJsonMap(data),
    );
  }
}
