// lib/providers/alerts_provider.dart
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/alert.dart';

final alertsProvider = StreamProvider<List<SmartHomeAlert>>((ref) {
  final dbRef = FirebaseDatabase.instance.ref('alerts');
  return dbRef.orderByChild('timestamp').onValue.map((event) {
    final data = event.snapshot.value;
    if (data == null) return <SmartHomeAlert>[];
    final map = data as Map<dynamic, dynamic>;
    final alerts = map.entries
        .map((e) => SmartHomeAlert.fromMap(
            e.key as String, e.value as Map<dynamic, dynamic>))
        .toList();
    // Sort newest first
    alerts.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return alerts;
  });
});

final unreadAlertsCountProvider = Provider<int>((ref) {
  final alerts = ref.watch(alertsProvider).value ?? [];
  return alerts.where((a) => !a.read).length;
});

class AlertService {
  static final DatabaseReference _alertsRef =
      FirebaseDatabase.instance.ref('alerts');

  static Future<void> markAsRead(String alertId) async {
    await _alertsRef.child(alertId).update({'read': true});
  }

  static Future<void> markAllAsRead() async {
    final snapshot = await _alertsRef.get();
    if (!snapshot.exists) return;
    final updates = <String, dynamic>{};
    final map = snapshot.value as Map<dynamic, dynamic>;
    for (final key in map.keys) {
      updates['$key/read'] = true;
    }
    await _alertsRef.update(updates);
  }

  static Future<void> deleteAlert(String alertId) async {
    await _alertsRef.child(alertId).remove();
  }
}
