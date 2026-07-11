// lib/models/usage_log.dart
class UsageLog {
  final String id;
  final String deviceId;
  final String deviceName;
  final UsageEvent event;
  final DateTime timestamp;
  final int? durationSeconds;

  const UsageLog({
    required this.id,
    required this.deviceId,
    required this.deviceName,
    required this.event,
    required this.timestamp,
    this.durationSeconds,
  });

  factory UsageLog.fromMap(String id, Map<dynamic, dynamic> map) {
    return UsageLog(
      id: id,
      deviceId: map['device_id'] as String? ?? '',
      deviceName: map['device_name'] as String? ?? 'Unknown Device',
      event: UsageEvent.values.firstWhere(
        (e) => e.name == (map['event'] as String? ?? 'ON'),
        orElse: () => UsageEvent.ON,
      ),
      timestamp: DateTime.fromMillisecondsSinceEpoch(
        (map['timestamp'] as int?) ?? 0,
      ),
      durationSeconds: map['duration_seconds'] as int?,
    );
  }

  Map<String, dynamic> toMap() => {
        'device_id': deviceId,
        'device_name': deviceName,
        'event': event.name,
        'timestamp': timestamp.millisecondsSinceEpoch,
        if (durationSeconds != null) 'duration_seconds': durationSeconds,
      };

  String get formattedDuration {
    if (durationSeconds == null) return '';
    final h = durationSeconds! ~/ 3600;
    final m = (durationSeconds! % 3600) ~/ 60;
    final s = durationSeconds! % 60;
    if (h > 0) return '${h}h ${m}m';
    if (m > 0) return '${m}m ${s}s';
    return '${s}s';
  }
}

enum UsageEvent { ON, OFF, AUTO_OFF, SAFETY_CUTOFF, SCHEDULE_ON, SCHEDULE_OFF }
