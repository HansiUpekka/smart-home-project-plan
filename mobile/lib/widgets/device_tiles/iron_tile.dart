// lib/widgets/device_tiles/iron_tile.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/device.dart';
import '../../providers/devices_provider.dart';
import '../../theme/app_theme.dart';
import '../status_badge.dart';

class IronTile extends ConsumerStatefulWidget {
  final Device device;
  const IronTile({super.key, required this.device});

  @override
  ConsumerState<IronTile> createState() => _IronTileState();
}

class _IronTileState extends ConsumerState<IronTile> {
  Timer? _timer;
  int _secondsRemaining = 0;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void didUpdateWidget(IronTile old) {
    super.didUpdateWidget(old);
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    if (widget.device.status == DeviceStatus.ON) {
      _secondsRemaining = widget.device.secondsRemaining ?? 0;
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        setState(() {
          if (_secondsRemaining > 0) _secondsRemaining--;
        });
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  void _showMaxDurationDialog() {
    int selectedMinutes =
        (widget.device.maxOnDuration ?? 1800) ~/ 60;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgPanel,
        title: const Text('Max Active Duration',
            style: TextStyle(color: AppColors.textPrimary)),
        content: StatefulBuilder(
          builder: (ctx, setS) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$selectedMinutes minutes',
                style: const TextStyle(
                    color: AppColors.danger,
                    fontSize: 24,
                    fontWeight: FontWeight.bold),
              ),
              Slider(
                value: selectedMinutes.toDouble(),
                min: 5,
                max: 120,
                divisions: 23,
                activeColor: AppColors.danger,
                onChanged: (v) =>
                    setS(() => selectedMinutes = v.round()),
              ),
              Text(
                'Device will auto-cut after $selectedMinutes min',
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 12),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel',
                style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              DeviceService.setMaxOnDuration(
                  widget.device.id, selectedMinutes * 60);
              Navigator.pop(ctx);
            },
            child: const Text('Save',
                style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final device = widget.device;
    final isOn = device.status == DeviceStatus.ON;
    final maxSec = device.maxOnDuration ?? 1800;
    final progress = isOn ? (1.0 - (_secondsRemaining / maxSec)).clamp(0.0, 1.0) : 0.0;
    final isWarning = isOn && _secondsRemaining < 300; // < 5 min

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: isOn
            ? LinearGradient(
                colors: [
                  (isWarning ? AppColors.danger : AppColors.warning)
                      .withOpacity(0.12),
                  AppColors.bgCard,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color: isOn ? null : AppColors.bgCard,
        border: Border.all(
          color: isOn
              ? (isWarning ? AppColors.danger : AppColors.warning)
                  .withOpacity(0.5)
              : const Color(0xFF1E3050),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isOn
                      ? AppColors.danger.withOpacity(0.15)
                      : AppColors.bgSurface,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.iron_rounded,
                  color: isOn ? AppColors.danger : AppColors.textMuted,
                  size: 22,
                ),
              ),
              Row(
                children: [
                  // Config button
                  IconButton(
                    icon: const Icon(Icons.timer_outlined,
                        color: AppColors.textSecondary, size: 20),
                    onPressed: _showMaxDurationDialog,
                    tooltip: 'Set max duration',
                  ),
                  Transform.scale(
                    scale: 0.8,
                    child: Switch(
                      value: isOn,
                      activeColor: AppColors.danger,
                      onChanged: (_) => DeviceService.toggleDevice(device),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(device.name, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          StatusBadge(status: device.status),
          if (isOn) ...[
            const SizedBox(height: 12),
            // Countdown timer
            Row(
              children: [
                Icon(
                  isWarning ? Icons.warning_rounded : Icons.timer_rounded,
                  size: 14,
                  color: isWarning ? AppColors.danger : AppColors.warning,
                ),
                const SizedBox(width: 4),
                Text(
                  'Cuts off in ${_formatTime(_secondsRemaining)}',
                  style: TextStyle(
                    color: isWarning ? AppColors.danger : AppColors.warning,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Progress bar
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: AppColors.bgSurface,
                valueColor: AlwaysStoppedAnimation<Color>(
                  isWarning ? AppColors.danger : AppColors.warning,
                ),
                minHeight: 4,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
