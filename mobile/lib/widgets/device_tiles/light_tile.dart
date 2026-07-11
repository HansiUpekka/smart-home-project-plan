// lib/widgets/device_tiles/light_tile.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/device.dart';
import '../../providers/devices_provider.dart';
import '../../theme/app_theme.dart';
import '../status_badge.dart';

class LightTile extends ConsumerWidget {
  final Device device;
  const LightTile({super.key, required this.device});

  void _showScheduleDialog(BuildContext context) {
    TimeOfDay onTime = const TimeOfDay(hour: 18, minute: 0);
    TimeOfDay offTime = const TimeOfDay(hour: 23, minute: 0);

    if (device.autoSchedule != null) {
      final parts = device.autoSchedule!.onTime.split(':');
      onTime = TimeOfDay(
          hour: int.parse(parts[0]), minute: int.parse(parts[1]));
      final parts2 = device.autoSchedule!.offTime.split(':');
      offTime = TimeOfDay(
          hour: int.parse(parts2[0]), minute: int.parse(parts2[1]));
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.bgPanel,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => _ScheduleSheet(device: device),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOn = device.status == DeviceStatus.ON;
    final hasSchedule = device.autoSchedule != null;

    return GestureDetector(
      onTap: () => DeviceService.toggleDevice(device),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: isOn
              ? LinearGradient(
                  colors: [
                    const Color(0xFFFFD600).withOpacity(0.12),
                    AppColors.bgCard,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: isOn ? null : AppColors.bgCard,
          border: Border.all(
            color: isOn
                ? const Color(0xFFFFD600).withOpacity(0.5)
                : const Color(0xFF1E3050),
            width: 1.5,
          ),
          boxShadow: isOn
              ? [
                  BoxShadow(
                    color: const Color(0xFFFFD600).withOpacity(0.08),
                    blurRadius: 20,
                    spreadRadius: 2,
                  )
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isOn
                        ? const Color(0xFFFFD600).withOpacity(0.15)
                        : AppColors.bgSurface,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    isOn
                        ? Icons.lightbulb_rounded
                        : Icons.lightbulb_outline_rounded,
                    color: isOn
                        ? const Color(0xFFFFD600)
                        : AppColors.textMuted,
                    size: 22,
                  ),
                ),
                Row(
                  children: [
                    // Schedule button
                    GestureDetector(
                      onTap: () => _showScheduleDialog(context),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: hasSchedule
                              ? AppColors.teal.withOpacity(0.15)
                              : AppColors.bgSurface,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: hasSchedule
                                ? AppColors.teal.withOpacity(0.3)
                                : const Color(0xFF1E3050),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.schedule_rounded,
                                size: 13,
                                color: hasSchedule
                                    ? AppColors.teal
                                    : AppColors.textMuted),
                            if (hasSchedule) ...[
                              const SizedBox(width: 4),
                              Text(
                                '${device.autoSchedule!.onTime}–${device.autoSchedule!.offTime}',
                                style: TextStyle(
                                    fontSize: 10,
                                    color: AppColors.teal,
                                    fontWeight: FontWeight.w600),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Transform.scale(
                      scale: 0.8,
                      child: Switch(
                        value: isOn,
                        activeColor: const Color(0xFFFFD600),
                        onChanged: (_) =>
                            DeviceService.toggleDevice(device),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(device.name,
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            StatusBadge(status: device.status),
          ],
        ),
      ),
    );
  }
}

class _ScheduleSheet extends ConsumerStatefulWidget {
  final Device device;
  const _ScheduleSheet({required this.device});

  @override
  ConsumerState<_ScheduleSheet> createState() => _ScheduleSheetState();
}

class _ScheduleSheetState extends ConsumerState<_ScheduleSheet> {
  late TimeOfDay _onTime;
  late TimeOfDay _offTime;
  late bool _enabled;

  @override
  void initState() {
    super.initState();
    _enabled = widget.device.autoSchedule != null;
    if (widget.device.autoSchedule != null) {
      final onParts = widget.device.autoSchedule!.onTime.split(':');
      _onTime = TimeOfDay(
          hour: int.parse(onParts[0]), minute: int.parse(onParts[1]));
      final offParts = widget.device.autoSchedule!.offTime.split(':');
      _offTime = TimeOfDay(
          hour: int.parse(offParts[0]), minute: int.parse(offParts[1]));
    } else {
      _onTime = const TimeOfDay(hour: 18, minute: 0);
      _offTime = const TimeOfDay(hour: 23, minute: 0);
    }
  }

  String _fmt(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Future<void> _pickTime(bool isOn) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isOn ? _onTime : _offTime,
      builder: (ctx, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(primary: AppColors.teal),
        ),
        child: child!,
      ),
    );
    if (picked == null) return;
    setState(() {
      if (isOn) _onTime = picked;
      else _offTime = picked;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Auto Schedule',
                  style: Theme.of(context).textTheme.headlineSmall),
              Switch(
                value: _enabled,
                onChanged: (v) => setState(() => _enabled = v),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_enabled) ...[
            _TimeRow(
              label: 'Turn ON at',
              time: _fmt(_onTime),
              onTap: () => _pickTime(true),
            ),
            const SizedBox(height: 12),
            _TimeRow(
              label: 'Turn OFF at',
              time: _fmt(_offTime),
              onTap: () => _pickTime(false),
            ),
            const SizedBox(height: 24),
          ],
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.teal,
                foregroundColor: AppColors.bgDeep,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                if (_enabled) {
                  DeviceService.setAutoSchedule(
                    widget.device.id,
                    AutoSchedule(
                        onTime: _fmt(_onTime),
                        offTime: _fmt(_offTime)),
                  );
                } else {
                  DeviceService.clearAutoSchedule(widget.device.id);
                }
                Navigator.pop(context);
              },
              child: const Text('Save Schedule',
                  style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _TimeRow extends StatelessWidget {
  final String label;
  final String time;
  final VoidCallback onTap;
  const _TimeRow(
      {required this.label, required this.time, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.bgSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF1E3050)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: const TextStyle(color: AppColors.textSecondary)),
            Text(time,
                style: const TextStyle(
                    color: AppColors.teal,
                    fontWeight: FontWeight.w700,
                    fontSize: 16)),
          ],
        ),
      ),
    );
  }
}
