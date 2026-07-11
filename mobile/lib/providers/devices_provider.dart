// lib/providers/devices_provider.dart
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/device.dart';

/// Stream of ALL devices from Firebase
final devicesProvider = StreamProvider<List<Device>>((ref) {
  final dbRef = FirebaseDatabase.instance.ref('devices');
  return dbRef.onValue.map((event) {
    final data = event.snapshot.value;
    if (data == null) return <Device>[];
    final map = data as Map<dynamic, dynamic>;
    return map.entries
        .map((e) => Device.fromMap(
            e.key as String, e.value as Map<dynamic, dynamic>))
        .toList();
  });
});

/// Devices filtered by floor ID
final devicesByFloorProvider =
    Provider.family<AsyncValue<List<Device>>, String>((ref, floorId) {
  return ref.watch(devicesProvider).whenData(
        (devices) => devices.where((d) => d.floorId == floorId).toList(),
      );
});

/// Single device provider (reacts to live updates)
final deviceProvider =
    Provider.family<AsyncValue<Device?>, String>((ref, deviceId) {
  return ref.watch(devicesProvider).whenData(
        (devices) => devices.firstWhere(
          (d) => d.id == deviceId,
          orElse: () => throw StateError('Device $deviceId not found'),
        ),
      );
});

// ─── Device mutation helpers ──────────────────────────────────────────────────

class DeviceService {
  static final DatabaseReference _devRef =
      FirebaseDatabase.instance.ref('devices');
  static final DatabaseReference _logsRef =
      FirebaseDatabase.instance.ref('usage_logs');

  /// Toggle an OUTLET or IRON device ON/OFF
  static Future<void> toggleDevice(Device device) async {
    final newStatus =
        device.status == DeviceStatus.ON ? DeviceStatus.OFF : DeviceStatus.ON;

    final updates = <String, dynamic>{
      '/devices/${device.id}/status': newStatus.name,
    };

    if (newStatus == DeviceStatus.ON) {
      updates['/devices/${device.id}/turned_on_at'] =
          DateTime.now().millisecondsSinceEpoch;
    } else {
      // Log usage when turning off
      final duration = device.secondsActive;
      await _logsRef.push().set({
        'device_id': device.id,
        'device_name': device.name,
        'event': 'OFF',
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        if (duration != null) 'duration_seconds': duration,
      });
      updates['/devices/${device.id}/turned_on_at'] = null;
    }

    await FirebaseDatabase.instance.ref().update(updates);
  }

  /// Toggle an individual switch within a MULTI_SWITCH device
  static Future<void> toggleSwitch(
      Device device, DeviceSwitch sw) async {
    final newStatus =
        sw.status == DeviceStatus.ON ? DeviceStatus.OFF : DeviceStatus.ON;

    // Determine overall device status: ON if any switch is ON
    final otherSwitches = device.switches.where((s) => s.id != sw.id);
    final anyOtherOn =
        otherSwitches.any((s) => s.status == DeviceStatus.ON);
    final overallStatus =
        (newStatus == DeviceStatus.ON || anyOtherOn) ? DeviceStatus.ON : DeviceStatus.OFF;

    await FirebaseDatabase.instance.ref().update({
      '/devices/${device.id}/switches/${sw.id}/status': newStatus.name,
      '/devices/${device.id}/status': overallStatus.name,
    });
  }

  /// Update the max_on_duration for an IRON device
  static Future<void> setMaxOnDuration(
      String deviceId, int seconds) async {
    await _devRef.child(deviceId).update({'max_on_duration': seconds});
  }

  /// Update the auto-schedule for a LIGHT device
  static Future<void> setAutoSchedule(
      String deviceId, AutoSchedule schedule) async {
    await _devRef.child(deviceId).update({
      'auto_schedule': schedule.toMap(),
    });
  }

  /// Clear auto-schedule for a LIGHT device
  static Future<void> clearAutoSchedule(String deviceId) async {
    await _devRef.child(deviceId).update({'auto_schedule': null});
  }

  /// Force a device into ERROR or DISCONNECTED state (for demo/testing)
  static Future<void> setDeviceStatus(
      String deviceId, DeviceStatus status) async {
    await _devRef.child(deviceId).update({'status': status.name});
  }
}
