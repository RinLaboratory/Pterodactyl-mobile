import 'json_types.dart';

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
