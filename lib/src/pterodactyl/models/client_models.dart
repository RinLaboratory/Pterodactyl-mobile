import 'json_types.dart';

class ClientAccount {
  const ClientAccount({
    required this.id,
    required this.admin,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.language,
  });

  final int id;
  final bool admin;
  final String username;
  final String email;
  final String firstName;
  final String lastName;
  final String language;

  factory ClientAccount.fromJson(JsonMap json) {
    final attributes = json.containsKey('attributes')
        ? asJsonMap(json['attributes'])
        : fractalAttributes(json);

    return ClientAccount(
      id: intValue(attributes['id']),
      admin: boolValue(attributes['admin']),
      username: attributes['username']?.toString() ?? '',
      email: attributes['email']?.toString() ?? '',
      firstName: attributes['first_name']?.toString() ?? '',
      lastName: attributes['last_name']?.toString() ?? '',
      language: attributes['language']?.toString() ?? '',
    );
  }

  String get displayName {
    final fullName = '$firstName $lastName'.trim();
    return fullName.isEmpty ? username : fullName;
  }
}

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

class ServerLimits {
  const ServerLimits({
    required this.memoryMb,
    required this.swapMb,
    required this.diskMb,
    required this.ioWeight,
    required this.cpuPercent,
    required this.oomDisabled,
    this.threads,
  });

  final int memoryMb;
  final int swapMb;
  final int diskMb;
  final int ioWeight;
  final int cpuPercent;
  final bool oomDisabled;
  final String? threads;

  factory ServerLimits.fromJson(JsonMap json) {
    return ServerLimits(
      memoryMb: intValue(json['memory']),
      swapMb: intValue(json['swap']),
      diskMb: intValue(json['disk']),
      ioWeight: intValue(json['io']),
      cpuPercent: intValue(json['cpu']),
      oomDisabled: boolValue(json['oom_disabled']),
      threads: json['threads']?.toString(),
    );
  }
}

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
      identifier: json['identifier']?.toString() ??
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
          .map((item) => ServerAllocation.fromJson(asJsonMap(item['attributes'])))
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

class ResourceUsage {
  const ResourceUsage({
    required this.memoryBytes,
    required this.cpuAbsolute,
    required this.diskBytes,
    required this.networkRxBytes,
    required this.networkTxBytes,
    required this.uptime,
  });

  final int memoryBytes;
  final double cpuAbsolute;
  final int diskBytes;
  final int networkRxBytes;
  final int networkTxBytes;
  final int uptime;

  factory ResourceUsage.fromJson(JsonMap json) {
    return ResourceUsage(
      memoryBytes: intValue(json['memory_bytes']),
      cpuAbsolute: doubleValue(json['cpu_absolute']),
      diskBytes: intValue(json['disk_bytes']),
      networkRxBytes: intValue(json['network_rx_bytes']),
      networkTxBytes: intValue(json['network_tx_bytes']),
      uptime: intValue(json['uptime']),
    );
  }
}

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

class WebsocketCredentials {
  const WebsocketCredentials({
    required this.token,
    required this.socket,
  });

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
