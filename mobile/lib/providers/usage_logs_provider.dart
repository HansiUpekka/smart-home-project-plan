// lib/providers/usage_logs_provider.dart
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/usage_log.dart';

final usageLogsProvider = StreamProvider<List<UsageLog>>((ref) {
  final dbRef = FirebaseDatabase.instance.ref('usage_logs');
  return dbRef.orderByChild('timestamp').limitToLast(200).onValue.map((event) {
    final data = event.snapshot.value;
    if (data == null) return <UsageLog>[];
    final map = data as Map<dynamic, dynamic>;
    final logs = map.entries
        .map((e) => UsageLog.fromMap(
            e.key as String, e.value as Map<dynamic, dynamic>))
        .toList();
    logs.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return logs;
  });
});

final logsByDeviceProvider =
    Provider.family<AsyncValue<List<UsageLog>>, String>((ref, deviceId) {
  return ref.watch(usageLogsProvider).whenData(
        (logs) => logs.where((l) => l.deviceId == deviceId).toList(),
      );
});

/// Daily usage totals (seconds) per device for chart rendering
final dailyUsageProvider = Provider<Map<String, double>>((ref) {
  final logs = ref.watch(usageLogsProvider).value ?? [];
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  final Map<String, double> totals = {};
  for (final log in logs) {
    if (log.timestamp.isAfter(today) && log.durationSeconds != null) {
      totals[log.deviceName] =
          (totals[log.deviceName] ?? 0) + (log.durationSeconds! / 3600.0);
    }
  }
  return totals;
});
