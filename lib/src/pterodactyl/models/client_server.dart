import 'json_types.dart';
import './server_limit.dart';
import './server_allocation.dart';

class ClientServer {
  const ClientServer({
    required this.identifier,
    required this.uuid,
    required this.name,
    required this.node,
    required this.description,
    required this.status,
    required this.serverOwner,
    required this.isNodeUnderMaintenance,
    required this.isTransferring,
    required this.limits,
    required this.allocations,
  });

  final String identifier;
  final String uuid;
  final String name;
  final String node;
  final String description;
  final String? status;
  final bool serverOwner;
  final bool isNodeUnderMaintenance;
  final bool isTransferring;
  final ServerLimits limits;
  final List<ServerAllocation> allocations;

  factory ClientServer.fromJson(JsonMap json) {
    final relationships = asJsonMap(json['relationships']);
    final allocationItems = asJsonList(
      asJsonMap(relationships['allocations'])['data'],
    );

    return ClientServer(
      identifier:
          json['identifier']?.toString() ??
          json['server_identifier']?.toString() ??
          '',
      uuid: json['uuid']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      node: json['node']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      status: json['status']?.toString(),
      serverOwner: boolValue(json['server_owner']),
      isNodeUnderMaintenance: boolValue(json['is_node_under_maintenance']),
      isTransferring: boolValue(json['is_transferring']),
      limits: ServerLimits.fromJson(asJsonMap(json['limits'])),
      allocations: allocationItems
          .map(asJsonMap)
          .map(
            (item) => ServerAllocation.fromJson(asJsonMap(item['attributes'])),
          )
          .toList(),
    );
  }

  ServerAllocation? get primaryAllocation {
    for (final allocation in allocations) {
      if (allocation.isDefault) return allocation;
    }
    return allocations.isEmpty ? null : allocations.first;
  }
}
