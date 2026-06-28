import 'json_types.dart';

class ServerAllocation {
  const ServerAllocation({
    required this.id,
    required this.ip,
    required this.port,
    required this.isDefault,
    this.alias,
    this.notes,
  });

  final int id;
  final String ip;
  final int port;
  final bool isDefault;
  final String? alias;
  final String? notes;

  factory ServerAllocation.fromJson(JsonMap json) {
    return ServerAllocation(
      id: intValue(json['id']),
      ip: json['ip']?.toString() ?? '',
      port: intValue(json['port']),
      isDefault: boolValue(json['is_default']),
      alias: json['ip_alias']?.toString(),
      notes: json['notes']?.toString(),
    );
  }

  String get address => '${alias?.isNotEmpty == true ? alias : ip}:$port';
}
