import 'json_types.dart';
import './resource_usage.dart';

class ServerStats {
  const ServerStats({
    required this.currentState,
    required this.isSuspended,
    required this.resources,
  });

  final String currentState;
  final bool isSuspended;
  final ResourceUsage resources;

  factory ServerStats.fromJson(JsonMap json) {
    final attributes = json.containsKey('attributes')
        ? asJsonMap(json['attributes'])
        : fractalAttributes(json);

    return ServerStats(
      currentState: attributes['current_state']?.toString() ?? 'unknown',
      isSuspended: boolValue(attributes['is_suspended']),
      resources: ResourceUsage.fromJson(asJsonMap(attributes['resources'])),
    );
  }
}
