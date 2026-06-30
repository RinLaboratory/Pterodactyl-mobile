import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:pterodactyl_mobile/src/core/errors/app_exception.dart';
import 'package:pterodactyl_mobile/src/core/http/panel_http_client.dart';
import 'package:pterodactyl_mobile/src/core/http/secure_cookie_store.dart';
import 'package:pterodactyl_mobile/src/features/credentials/models/active_account.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/api/client_api.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/api/realtime_service.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/models/dashboard_server.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/models/server_file_object.dart';

import 'server_file_paths.dart';

class ServerViewService {
  const ServerViewService(this._cookieStore);

  final SecureCookieStore _cookieStore;

  ClientApi clientFor(ActiveAccount activeAccount) {
    return ClientApi(_httpClientFor(activeAccount));
  }

  PterodactylRealtimeService realtimeFor(ActiveAccount activeAccount) {
    return PterodactylRealtimeService(
      clientApi: clientFor(activeAccount),
      cookieStore: _cookieStore,
      activeAccount: activeAccount,
    );
  }

  Future<DashboardServer> loadServer(
    ActiveAccount activeAccount,
    String serverIdentifier,
  ) async {
    final api = clientFor(activeAccount);
    final server = await api.getServer(
      serverIdentifier,
      include: 'allocations',
    );

    try {
      final stats = await api.getServerResources(server.identifier);
      return DashboardServer(server: server, stats: stats);
    } on CloudflareAccessException {
      rethrow;
    } on PterodactylApiException catch (error) {
      if (error.isUnauthenticatedSession) rethrow;
      return DashboardServer(server: server, statsError: error);
    } on Object catch (error) {
      return DashboardServer(server: server, statsError: error);
    }
  }

  Future<List<ServerFileObject>> listFiles(
    ActiveAccount activeAccount,
    String serverIdentifier, {
    required String directory,
  }) {
    return clientFor(activeAccount).listFiles(
      serverIdentifier,
      directory: normalizeServerDirectory(directory),
    );
  }

  Future<void> createFolder(
    ActiveAccount activeAccount,
    String serverIdentifier, {
    required String root,
    required String name,
  }) {
    return clientFor(activeAccount).createFolder(
      serverIdentifier,
      root: normalizeServerDirectory(root),
      name: name.trim(),
    );
  }

  Future<void> createFile(
    ActiveAccount activeAccount,
    String serverIdentifier, {
    required String directory,
    required String name,
  }) {
    return clientFor(activeAccount).writeFile(
      serverIdentifier,
      file: joinServerPath(directory, name),
      contents: '',
    );
  }

  Future<void> renameFile(
    ActiveAccount activeAccount,
    String serverIdentifier, {
    required String root,
    required String from,
    required String to,
  }) {
    return clientFor(activeAccount).renameFiles(
      serverIdentifier,
      root: normalizeServerDirectory(root),
      files: <Map<String, String>>[
        <String, String>{'from': from, 'to': to},
      ],
    );
  }

  Future<void> moveFile(
    ActiveAccount activeAccount,
    String serverIdentifier, {
    required String root,
    required String from,
    required String destination,
  }) {
    return renameFile(
      activeAccount,
      serverIdentifier,
      root: root,
      from: from,
      to: joinServerPath(destination, from),
    );
  }

  Future<void> archiveFiles(
    ActiveAccount activeAccount,
    String serverIdentifier, {
    required String root,
    required List<String> files,
  }) async {
    await clientFor(activeAccount).compressFiles(
      serverIdentifier,
      root: normalizeServerDirectory(root),
      files: files,
    );
  }

  Future<void> decompressFile(
    ActiveAccount activeAccount,
    String serverIdentifier, {
    required String root,
    required String file,
  }) {
    return clientFor(activeAccount).decompressFile(
      serverIdentifier,
      root: normalizeServerDirectory(root),
      file: file,
    );
  }

  Future<void> deleteFiles(
    ActiveAccount activeAccount,
    String serverIdentifier, {
    required String root,
    required List<String> files,
  }) {
    return clientFor(activeAccount).deleteFiles(
      serverIdentifier,
      root: normalizeServerDirectory(root),
      files: files,
    );
  }

  Future<void> uploadFiles(
    ActiveAccount activeAccount,
    String serverIdentifier, {
    required String directory,
    required List<ServerUploadFile> files,
  }) async {
    if (files.isEmpty) return;

    final uploadUrl = await clientFor(
      activeAccount,
    ).getFileUploadUrl(serverIdentifier);
    final form = FormData();
    form.fields.add(MapEntry('directory', normalizeServerDirectory(directory)));
    for (final file in files) {
      form.files.add(MapEntry('files', await file.toMultipartFile()));
    }

    try {
      final response = await Dio().postUri<dynamic>(
        uploadUrl,
        data: form,
        options: Options(validateStatus: (_) => true),
      );
      final statusCode = response.statusCode ?? 0;
      if (statusCode >= 400) {
        throw PterodactylApiException(
          message: 'No se pudieron subir los archivos.',
          statusCode: statusCode,
          errors: const <PterodactylApiError>[],
        );
      }
    } on DioException catch (error) {
      throw AppException(
        'No se pudieron subir los archivos.',
        layer: FailureLayer.network,
        cause: error,
      );
    }
  }

  Future<void> sendPowerSignal(
    ActiveAccount activeAccount,
    String serverIdentifier,
    String signal,
  ) {
    return clientFor(activeAccount).sendPowerSignal(serverIdentifier, signal);
  }

  PanelHttpClient _httpClientFor(ActiveAccount activeAccount) {
    return PanelHttpClient(
      profileId: activeAccount.profileId,
      baseUri: activeAccount.baseUri,
      cookieStore: _cookieStore,
    );
  }
}

class ServerUploadFile {
  const ServerUploadFile({required this.name, this.path, this.bytes});

  final String name;
  final String? path;
  final Uint8List? bytes;

  Future<MultipartFile> toMultipartFile() {
    final filePath = path;
    if (filePath != null && filePath.isNotEmpty) {
      return MultipartFile.fromFile(filePath, filename: name);
    }

    final data = bytes;
    if (data != null) {
      return Future<MultipartFile>.value(
        MultipartFile.fromBytes(data, filename: name),
      );
    }

    throw const AppException(
      'El archivo seleccionado no se puede leer.',
      layer: FailureLayer.validation,
    );
  }
}
