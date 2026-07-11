// lib/models/device.dart
class DeviceSwitch {
  final String id;
  final String name;
  DeviceStatus status;

  DeviceSwitch({
    required this.id,
    required this.name,
    this.status = DeviceStatus.OFF,
  });

  factory DeviceSwitch.fromMap(String id, Map<dynamic, dynamic> map) {
    return DeviceSwitch(
      id: id,
      name: map['name'] as String? ?? 'Switch $id',
      status: DeviceStatus.values.firstWhere(
        (e) => e.name == (map['status'] as String? ?? 'OFF'),
        orElse: () => DeviceStatus.OFF,
      ),
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'status': status.name,
      };
}

class AutoSchedule {
  final String onTime;  // "HH:mm" 24h format
  final String offTime; // "HH:mm" 24h format

  const AutoSchedule({required this.onTime, required this.offTime});

  factory AutoSchedule.fromMap(Map<dynamic, dynamic> map) {
    return AutoSchedule(
      onTime: map['on_time'] as String? ?? '07:00',
      offTime: map['off_time'] as String? ?? '22:00',
    );
  }

  Map<String, dynamic> toMap() => {
        'on_time': onTime,
        'off_time': offTime,
      };
}

class Device {
  final String id;
  final String floorId;
  String name;
  final DeviceType type;
  final double gridX;
  final double gridY;
  DeviceStatus status;
  final int? maxOnDuration;     // seconds, IRON only
  final DateTime? turnedOnAt;   // when device was last turned ON
  final AutoSchedule? autoSchedule; // LIGHT only
  List<DeviceSwitch> switches;  // MULTI_SWITCH only
  final String? cameraUri;      // CAMERA only

  Device({
    required this.id,
    required this.floorId,
    required this.name,
    required this.type,
    required this.gridX,
    required this.gridY,
    this.status = DeviceStatus.OFF,
    this.maxOnDuration,
    this.turnedOnAt,
    this.autoSchedule,
    this.switches = const [],
    this.cameraUri,
  });

  factory Device.fromMap(String id, Map<dynamic, dynamic> map) {
    List<DeviceSwitch> switches = [];
    if (map['switches'] != null) {
      final switchMap = map['switches'] as Map<dynamic, dynamic>;
      switches = switchMap.entries
          .map((e) => DeviceSwitch.fromMap(
              e.key as String, e.value as Map<dynamic, dynamic>))
          .toList();
    }

    AutoSchedule? schedule;
    if (map['auto_schedule'] != null) {
      schedule = AutoSchedule.fromMap(
          map['auto_schedule'] as Map<dynamic, dynamic>);
    }

    DateTime? turnedOnAt;
    if (map['turned_on_at'] != null) {
      turnedOnAt = DateTime.fromMillisecondsSinceEpoch(
          map['turned_on_at'] as int);
    }

    return Device(
      id: id,
      floorId: map['floor_id'] as String? ?? '',
      name: map['name'] as String? ?? 'Device',
      type: DeviceType.values.firstWhere(
        (e) => e.name == (map['type'] as String? ?? 'OUTLET'),
        orElse: () => DeviceType.OUTLET,
      ),
      gridX: (map['grid_x'] as num?)?.toDouble() ?? 0.0,
      gridY: (map['grid_y'] as num?)?.toDouble() ?? 0.0,
      status: DeviceStatus.values.firstWhere(
        (e) => e.name == (map['status'] as String? ?? 'OFF'),
        orElse: () => DeviceStatus.OFF,
      ),
      maxOnDuration: map['max_on_duration'] as int?,
      turnedOnAt: turnedOnAt,
      autoSchedule: schedule,
      switches: switches,
      cameraUri: map['camera_uri'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
        'floor_id': floorId,
        'name': name,
        'type': type.name,
        'grid_x': gridX,
        'grid_y': gridY,
        'status': status.name,
        if (maxOnDuration != null) 'max_on_duration': maxOnDuration,
        if (turnedOnAt != null)
          'turned_on_at': turnedOnAt!.millisecondsSinceEpoch,
        if (autoSchedule != null) 'auto_schedule': autoSchedule!.toMap(),
        if (switches.isNotEmpty)
          'switches': {
            for (final s in switches) s.id: s.toMap(),
          },
        if (cameraUri != null) 'camera_uri': cameraUri,
      };

  /// Returns seconds since device turned on (null if OFF)
  int? get secondsActive {
    if (status != DeviceStatus.ON || turnedOnAt == null) return null;
    return DateTime.now().difference(turnedOnAt!).inSeconds;
  }

  /// Returns seconds remaining before cutoff (null if not an iron or OFF)
  int? get secondsRemaining {
    if (type != DeviceType.IRON || maxOnDuration == null) return null;
    final active = secondsActive;
    if (active == null) return null;
    final remaining = maxOnDuration! - active;
    return remaining < 0 ? 0 : remaining;
  }

  bool get isSafetyCritical => type == DeviceType.IRON;
}

enum DeviceType { OUTLET, MULTI_SWITCH, IRON, LIGHT, CAMERA }

enum DeviceStatus { ON, OFF, ERROR, DISCONNECTED }

extension DeviceStatusColor on DeviceStatus {
  static const Map<DeviceStatus, int> _colorMap = {
    DeviceStatus.ON: 0xFF00C896,
    DeviceStatus.OFF: 0xFF6B7280,
    DeviceStatus.ERROR: 0xFFFF4444,
    DeviceStatus.DISCONNECTED: 0xFFFF9800,
  };

  int get colorValue => _colorMap[this]!;
}

extension DeviceTypeIcon on DeviceType {
  String get iconAsset {
    switch (this) {
      case DeviceType.OUTLET:
        return 'assets/icons/outlet.png';
      case DeviceType.MULTI_SWITCH:
        return 'assets/icons/switch.png';
      case DeviceType.IRON:
        return 'assets/icons/iron.png';
      case DeviceType.LIGHT:
        return 'assets/icons/light.png';
      case DeviceType.CAMERA:
        return 'assets/icons/camera.png';
    }
  }

  String get label {
    switch (this) {
      case DeviceType.OUTLET:
        return 'Power Outlet';
      case DeviceType.MULTI_SWITCH:
        return 'Multi-Switch';
      case DeviceType.IRON:
        return 'Iron / Hazard Slot';
      case DeviceType.LIGHT:
        return 'Smart Light';
      case DeviceType.CAMERA:
        return 'Security Camera';
    }
  }
}
