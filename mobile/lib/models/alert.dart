// lib/models/alert.dart
class SmartHomeAlert {
  final String id;
  final String deviceId;
  final String deviceName;
  final String message;
  final AlertSeverity severity;
  final DateTime timestamp;
  bool read;

  SmartHomeAlert({
    required this.id,
    required this.deviceId,
    required this.deviceName,
    required this.message,
    required this.severity,
    required this.timestamp,
    this.read = false,
  });

  factory SmartHomeAlert.fromMap(String id, Map<dynamic, dynamic> map) {
    return SmartHomeAlert(
      id: id,
      deviceId: map['device_id'] as String? ?? '',
      deviceName: map['device_name'] as String? ?? 'Unknown',
      message: map['message'] as String? ?? '',
      severity: AlertSeverity.values.firstWhere(
        (e) => e.name == (map['severity'] as String? ?? 'WARNING'),
        orElse: () => AlertSeverity.WARNING,
      ),
      timestamp: DateTime.fromMillisecondsSinceEpoch(
        (map['timestamp'] as int?) ?? 0,
      ),
      read: (map['read'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toMap() => {
        'device_id': deviceId,
        'device_name': deviceName,
        'message': message,
        'severity': severity.name,
        'timestamp': timestamp.millisecondsSinceEpoch,
        'read': read,
      };
}

enum AlertSeverity { INFO, WARNING, CRITICAL }
