import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/io.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../../core/errors/app_exception.dart';
import '../../core/http/secure_cookie_store.dart';
import '../../features/credentials/models/credential_models.dart';
import '../models/client_models.dart';
import '../models/json_types.dart';
import 'client_api.dart';

class WingsEvent {
  const WingsEvent({
    required this.event,
    required this.args,
  });

  final String event;
  final List<Object?> args;
}

class PterodactylRealtimeService {
  PterodactylRealtimeService({
    required ClientApi clientApi,
    required SecureCookieStore cookieStore,
    required ActiveAccount activeAccount,
  })  : _clientApi = clientApi,
        _cookieStore = cookieStore,
        _activeAccount = activeAccount;

  final ClientApi _clientApi;
  final SecureCookieStore _cookieStore;
  final ActiveAccount _activeAccount;
  final StreamController<WingsEvent> _events = StreamController<WingsEvent>.broadcast();

  WebSocketChannel? _channel;
  String? _serverIdentifier;

  Stream<WingsEvent> get events => _events.stream;

  Future<void> connect(String serverIdentifier) async {
    await disconnect();
    _serverIdentifier = serverIdentifier;

    final credentials = await _clientApi.getWebsocketCredentials(serverIdentifier);
    await _open(credentials);
  }

  Future<void> disconnect({int? code, String? reason}) async {
    final channel = _channel;
    _channel = null;
    await channel?.sink.close(code, reason);
  }

  void send(String event, [Object? payload]) {
    final channel = _channel;
    if (channel == null) {
      throw const AppException(
        'El WebSocket no esta conectado.',
        layer: FailureLayer.websocket,
      );
    }

    final args = payload == null
        ? <Object?>[]
        : payload is List
            ? List<Object?>.from(payload)
            : <Object?>[payload];

    channel.sink.add(jsonEncode(<String, Object?>{
      'event': event,
      'args': args,
    }));
  }

  Future<void> _open(WebsocketCredentials credentials) async {
    final socketUri = Uri.parse(credentials.socket);
    final cookieHeader = await _cookieStore.headerFor(
      profileId: _activeAccount.profileId,
      uri: socketUri,
    );

    final headers = <String, dynamic>{
      if (cookieHeader != null) 'Cookie': cookieHeader,
    };

    final channel = IOWebSocketChannel.connect(socketUri, headers: headers);
    _channel = channel;
    send('auth', credentials.token);

    channel.stream.listen(
      _handleMessage,
      onError: (Object error) {
        _events.add(WingsEvent(event: 'SOCKET_ERROR', args: <Object?>[error]));
      },
      onDone: () {
        _events.add(const WingsEvent(event: 'SOCKET_CLOSE', args: <Object?>[]));
      },
    );
  }

  Future<void> _handleMessage(Object? raw) async {
    final decoded = raw is String ? jsonDecode(raw) : raw;
    final map = asJsonMap(decoded);
    final event = map['event']?.toString() ?? 'unknown';
    final args = asJsonList(map['args']);

    _events.add(WingsEvent(event: event, args: args));

    if (event == 'token expiring' ||
        event == 'token expired' ||
        event == 'jwt error') {
      final server = _serverIdentifier;
      if (server == null) return;

      final refreshed = await _clientApi.getWebsocketCredentials(server);
      send('auth', refreshed.token);
    }
  }
}
