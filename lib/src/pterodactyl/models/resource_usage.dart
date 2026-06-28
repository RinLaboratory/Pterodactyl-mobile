import 'json_types.dart';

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
