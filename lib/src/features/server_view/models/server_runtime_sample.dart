import 'dart:convert';

import 'package:pterodactyl_mobile/src/pterodactyl/models/json_types.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/models/resource_usage.dart';

class ServerRuntimeSample {
  const ServerRuntimeSample({
    required this.timestamp,
    required this.state,
    required this.resources,
    required this.networkRxRateBytes,
    required this.networkTxRateBytes,
  });

  final DateTime timestamp;
  final String state;
  final ResourceUsage resources;
  final double networkRxRateBytes;
  final double networkTxRateBytes;

  factory ServerRuntimeSample.fromStatsPayload(
    Object? payload, {
    ServerRuntimeSample? previous,
    DateTime? timestamp,
  }) {
    final now = timestamp ?? DateTime.now();
    final decoded = payload is String ? jsonDecode(payload) : payload;
    final json = asJsonMap(decoded);
    final resourcesJson = json.containsKey('resources')
        ? asJsonMap(json['resources'])
        : json;
    final networkJson = asJsonMap(resourcesJson['network']);
    final resources = ResourceUsage.fromJson(<String, Object?>{
      'memory_bytes':
          resourcesJson['memory_bytes'] ?? resourcesJson['memoryBytes'],
      'cpu_absolute':
          resourcesJson['cpu_absolute'] ?? resourcesJson['cpuAbsolute'],
      'disk_bytes': resourcesJson['disk_bytes'] ?? resourcesJson['diskBytes'],
      'network_rx_bytes':
          resourcesJson['network_rx_bytes'] ??
          resourcesJson['networkRxBytes'] ??
          networkJson['rx_bytes'] ??
          networkJson['rxBytes'],
      'network_tx_bytes':
          resourcesJson['network_tx_bytes'] ??
          resourcesJson['networkTxBytes'] ??
          networkJson['tx_bytes'] ??
          networkJson['txBytes'],
      'uptime': resourcesJson['uptime'],
    });

    final previousSample = previous;
    final elapsedSeconds = previousSample == null
        ? 0.0
        : now.difference(previousSample.timestamp).inMilliseconds / 1000;
    final rxRate = previousSample == null || elapsedSeconds <= 0
        ? 0.0
        : (resources.networkRxBytes - previousSample.resources.networkRxBytes) /
              elapsedSeconds;
    final txRate = previousSample == null || elapsedSeconds <= 0
        ? 0.0
        : (resources.networkTxBytes - previousSample.resources.networkTxBytes) /
              elapsedSeconds;

    return ServerRuntimeSample(
      timestamp: now,
      state:
          json['state']?.toString() ??
          json['current_state']?.toString() ??
          json['currentState']?.toString() ??
          previous?.state ??
          'unknown',
      resources: resources,
      networkRxRateBytes: rxRate < 0 ? 0 : rxRate,
      networkTxRateBytes: txRate < 0 ? 0 : txRate,
    );
  }
}

class RuntimeSampleBuffer {
  RuntimeSampleBuffer({this.maxSamples = 120});

  final int maxSamples;
  final List<ServerRuntimeSample> _samples = <ServerRuntimeSample>[];

  List<ServerRuntimeSample> get samples =>
      List<ServerRuntimeSample>.unmodifiable(_samples);

  ServerRuntimeSample? get last => _samples.isEmpty ? null : _samples.last;

  void add(ServerRuntimeSample sample) {
    _samples.add(sample);
    final overflow = _samples.length - maxSamples;
    if (overflow > 0) _samples.removeRange(0, overflow);
  }
}
