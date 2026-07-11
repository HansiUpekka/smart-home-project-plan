// lib/demo/mock_data.dart
// Demo data used when Firebase is not yet configured.
// Remove this file once you've added your Firebase credentials.

import '../models/device.dart';
import '../models/floor.dart';
import '../models/alert.dart';
import '../models/usage_log.dart';

final List<Floor> mockFloors = [
  const Floor(
    id: 'floor_1',
    name: 'Ground Floor',
    planImageAsset: 'assets/floor_plans/ground_floor.png',
    gridRows: 10,
    gridCols: 10,
  ),
  const Floor(
    id: 'floor_2',
    name: 'Upper Floor',
    planImageAsset: 'assets/floor_plans/upper_floor.png',
    gridRows: 10,
    gridCols: 10,
  ),
];

final List<Device> mockDevices = [
  // ── Ground Floor ──────────────────────────────────────────
  Device(
    id: 'd1', floorId: 'floor_1', name: 'Living Room Light',
    type: DeviceType.LIGHT, gridX: 2.5, gridY: 3.0,
    status: DeviceStatus.ON,
    autoSchedule: const AutoSchedule(onTime: '18:00', offTime: '23:00'),
  ),
  Device(
    id: 'd2', floorId: 'floor_1', name: 'TV Outlet',
    type: DeviceType.OUTLET, gridX: 3.5, gridY: 4.5,
    status: DeviceStatus.ON,
  ),
  Device(
    id: 'd3', floorId: 'floor_1', name: 'Clothes Iron',
    type: DeviceType.IRON, gridX: 5.0, gridY: 6.0,
    status: DeviceStatus.OFF,
    maxOnDuration: 1800,
  ),
  Device(
    id: 'd4', floorId: 'floor_1', name: 'Kitchen Switches',
    type: DeviceType.MULTI_SWITCH, gridX: 7.0, gridY: 2.0,
    status: DeviceStatus.ON,
    switches: [
      DeviceSwitch(id: 'sw1', name: 'Cooker Hood', status: DeviceStatus.ON),
      DeviceSwitch(id: 'sw2', name: 'Counter Lights', status: DeviceStatus.OFF),
      DeviceSwitch(id: 'sw3', name: 'Dishwasher', status: DeviceStatus.ON),
    ],
  ),
  Device(
    id: 'd5', floorId: 'floor_1', name: 'Front Door Camera',
    type: DeviceType.CAMERA, gridX: 0.5, gridY: 5.0,
    status: DeviceStatus.ON,
    cameraUri: 'https://picsum.photos/seed/cam1/640/360',
  ),
  Device(
    id: 'd6', floorId: 'floor_1', name: 'Router Outlet',
    type: DeviceType.OUTLET, gridX: 8.5, gridY: 7.5,
    status: DeviceStatus.ERROR,
  ),
  // ── Upper Floor ───────────────────────────────────────────
  Device(
    id: 'd7', floorId: 'floor_2', name: 'Master Bedroom Light',
    type: DeviceType.LIGHT, gridX: 2.0, gridY: 2.0,
    status: DeviceStatus.OFF,
    autoSchedule: const AutoSchedule(onTime: '20:00', offTime: '06:00'),
  ),
  Device(
    id: 'd8', floorId: 'floor_2', name: 'Study Outlet',
    type: DeviceType.OUTLET, gridX: 7.5, gridY: 6.0,
    status: DeviceStatus.OFF,
  ),
  Device(
    id: 'd9', floorId: 'floor_2', name: 'Hallway Camera',
    type: DeviceType.CAMERA, gridX: 5.0, gridY: 4.0,
    status: DeviceStatus.ON,
    cameraUri: 'https://picsum.photos/seed/cam2/640/360',
  ),
  Device(
    id: 'd10', floorId: 'floor_2', name: 'Bedroom Switches',
    type: DeviceType.MULTI_SWITCH, gridX: 1.5, gridY: 5.0,
    status: DeviceStatus.OFF,
    switches: [
      DeviceSwitch(id: 'sw1', name: 'Ceiling Fan', status: DeviceStatus.OFF),
      DeviceSwitch(id: 'sw2', name: 'Bedside Lamp', status: DeviceStatus.OFF),
    ],
  ),
  Device(
    id: 'd11', floorId: 'floor_2', name: 'Bedroom Iron',
    type: DeviceType.IRON, gridX: 8.0, gridY: 3.0,
    status: DeviceStatus.ON,
    maxOnDuration: 900,
    turnedOnAt: DateTime.now().subtract(const Duration(minutes: 8)),
  ),
];

final List<SmartHomeAlert> mockAlerts = [
  SmartHomeAlert(
    id: 'a1', deviceId: 'd3', deviceName: 'Clothes Iron',
    message: 'Auto safety cutoff after 30m 00s. Max duration (30 min) exceeded.',
    severity: AlertSeverity.CRITICAL,
    timestamp: DateTime.now().subtract(const Duration(hours: 1)),
    read: false,
  ),
  SmartHomeAlert(
    id: 'a2', deviceId: 'd1', deviceName: 'Living Room Light',
    message: 'Turned ON automatically at 18:00 per schedule (18:00–23:00).',
    severity: AlertSeverity.INFO,
    timestamp: DateTime.now().subtract(const Duration(hours: 2)),
    read: true,
  ),
  SmartHomeAlert(
    id: 'a3', deviceId: 'd6', deviceName: 'Router Outlet',
    message: 'Device reported ERROR status. Check connection.',
    severity: AlertSeverity.WARNING,
    timestamp: DateTime.now().subtract(const Duration(minutes: 15)),
    read: false,
  ),
];

final List<UsageLog> mockLogs = [
  UsageLog(
    id: 'l1', deviceId: 'd1', deviceName: 'Living Room Light',
    event: UsageEvent.SCHEDULE_ON,
    timestamp: DateTime.now().subtract(const Duration(hours: 2)),
  ),
  UsageLog(
    id: 'l2', deviceId: 'd3', deviceName: 'Clothes Iron',
    event: UsageEvent.SAFETY_CUTOFF,
    timestamp: DateTime.now().subtract(const Duration(hours: 1)),
    durationSeconds: 1800,
  ),
  UsageLog(
    id: 'l3', deviceId: 'd2', deviceName: 'TV Outlet',
    event: UsageEvent.ON,
    timestamp: DateTime.now().subtract(const Duration(minutes: 45)),
  ),
  UsageLog(
    id: 'l4', deviceId: 'd4', deviceName: 'Kitchen Switches',
    event: UsageEvent.OFF,
    timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
    durationSeconds: 3600,
  ),
  UsageLog(
    id: 'l5', deviceId: 'd11', deviceName: 'Bedroom Iron',
    event: UsageEvent.ON,
    timestamp: DateTime.now().subtract(const Duration(minutes: 8)),
  ),
];

final Map<String, double> mockDailyUsage = {
  'Living Room Light': 2.5,
  'TV Outlet': 4.0,
  'Clothes Iron': 0.5,
  'Kitchen Switches': 1.2,
  'Master Bedroom Light': 0.8,
};
