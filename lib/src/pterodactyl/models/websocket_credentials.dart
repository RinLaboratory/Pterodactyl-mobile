import 'json_types.dart';

class WebsocketCredentials {
  const WebsocketCredentials({required this.token, required this.socket});

  final String token;
  final String socket;

  factory WebsocketCredentials.fromJson(JsonMap json) {
    final data = asJsonMap(json['data']);
    return WebsocketCredentials(
      token: data['token']?.toString() ?? '',
      socket: data['socket']?.toString() ?? '',
    );
  }
}
