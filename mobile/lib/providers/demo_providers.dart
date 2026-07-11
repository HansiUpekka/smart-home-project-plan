// lib/providers/demo_providers.dart
// Riverpod providers that serve mock data in demo mode.
// These are used when kDemoMode == true (no Firebase configured).

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../main.dart';
import '../models/device.dart';
import '../models/floor.dart';
import '../models/alert.dart';
import '../models/usage_log.dart';
import '../demo/mock_data.dart';

// ── Floors ────────────────────────────────────────────────────────────────────
final demoFloorsProvider = StateNotifierProvider<_FloorsNotifier, List<Floor>>(
  (ref) => _FloorsNotifier(),
);

class _FloorsNotifier extends StateNotifier<List<Floor>> {
  _FloorsNotifier() : super(mockFloors);
}

// ── Devices ───────────────────────────────────────────────────────────────────
final demoDevicesProvider =
    StateNotifierProvider<_DevicesNotifier, List<Device>>(
  (ref) => _DevicesNotifier(),
);

class _DevicesNotifier extends StateNotifier<List<Device>> {
  _DevicesNotifier() : super(List.from(mockDevices));

  void toggleDevice(String deviceId) {
    state = state.map((d) {
      if (d.id != deviceId) return d;
      final newStatus =
          d.status == DeviceStatus.ON ? DeviceStatus.OFF : DeviceStatus.ON;
      return Device(
        id: d.id, floorId: d.floorId, name: d.name, type: d.type,
        gridX: d.gridX, gridY: d.gridY, status: newStatus,
        maxOnDuration: d.maxOnDuration,
        turnedOnAt: newStatus == DeviceStatus.ON ? DateTime.now() : null,
        autoSchedule: d.autoSchedule, switches: d.switches,
        cameraUri: d.cameraUri,
      );
    }).toList();
  }

  void toggleSwitch(String deviceId, String switchId) {
    state = state.map((d) {
      if (d.id != deviceId) return d;
      final newSwitches = d.switches.map((sw) {
        if (sw.id != switchId) return sw;
        return DeviceSwitch(
          id: sw.id, name: sw.name,
          status: sw.status == DeviceStatus.ON
              ? DeviceStatus.OFF
              : DeviceStatus.ON,
        );
      }).toList();
      final anyOn = newSwitches.any((sw) => sw.status == DeviceStatus.ON);
      return Device(
        id: d.id, floorId: d.floorId, name: d.name, type: d.type,
        gridX: d.gridX, gridY: d.gridY,
        status: anyOn ? DeviceStatus.ON : DeviceStatus.OFF,
        maxOnDuration: d.maxOnDuration, turnedOnAt: d.turnedOnAt,
        autoSchedule: d.autoSchedule, switches: newSwitches,
        cameraUri: d.cameraUri,
      );
    }).toList();
  }
}

// ── Devices by Floor ──────────────────────────────────────────────────────────
final demoDevicesByFloorProvider =
    Provider.family<List<Device>, String>((ref, floorId) {
  return ref.watch(demoDevicesProvider)
      .where((d) => d.floorId == floorId)
      .toList();
});

// ── Alerts ────────────────────────────────────────────────────────────────────
final demoAlertsProvider =
    StateNotifierProvider<_AlertsNotifier, List<SmartHomeAlert>>(
  (ref) => _AlertsNotifier(),
);

class _AlertsNotifier extends StateNotifier<List<SmartHomeAlert>> {
  _AlertsNotifier() : super(List.from(mockAlerts));

  void markAsRead(String alertId) {
    state = state.map((a) {
      if (a.id != alertId) return a;
      return SmartHomeAlert(
        id: a.id, deviceId: a.deviceId, deviceName: a.deviceName,
        message: a.message, severity: a.severity,
        timestamp: a.timestamp, read: true,
      );
    }).toList();
  }

  void markAllAsRead() {
    state = state.map((a) => SmartHomeAlert(
      id: a.id, deviceId: a.deviceId, deviceName: a.deviceName,
      message: a.message, severity: a.severity,
      timestamp: a.timestamp, read: true,
    )).toList();
  }

  void delete(String alertId) {
    state = state.where((a) => a.id != alertId).toList();
  }
}

final demoUnreadCountProvider = Provider<int>((ref) {
  return ref.watch(demoAlertsProvider).where((a) => !a.read).length;
});

// ── Usage Logs ────────────────────────────────────────────────────────────────
final demoLogsProvider = Provider<List<UsageLog>>((ref) => mockLogs);
final demoDailyUsageProvider = Provider<Map<String, double>>((ref) => mockDailyUsage);
