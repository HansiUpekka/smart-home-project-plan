// lib/widgets/device_tiles/camera_tile.dart
import 'dart:async';
import 'package:flutter/material.dart';
import '../../models/device.dart';
import '../../theme/app_theme.dart';
import '../status_badge.dart';

// Mock camera feeds (using picsum with consistent seeds for demo)
const _mockFeeds = [
  'https://picsum.photos/seed/cam_a/640/360',
  'https://picsum.photos/seed/cam_b/640/360',
  'https://picsum.photos/seed/cam_c/640/360',
];

class CameraTile extends StatefulWidget {
  final Device device;
  const CameraTile({super.key, required this.device});

  @override
  State<CameraTile> createState() => _CameraTileState();
}

class _CameraTileState extends State<CameraTile> {
  bool _expanded = false;
  int _feedIndex = 0;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    // Simulate rotating snapshots every 5 seconds
    _refreshTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted) return;
      setState(() {
        _feedIndex = (_feedIndex + 1) % _mockFeeds.length;
      });
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final device = widget.device;
    final isOn = device.status == DeviceStatus.ON;
    final feedUrl = device.cameraUri ?? _mockFeeds[_feedIndex];

    return GestureDetector(
      onTap: () => setState(() => _expanded = !_expanded),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: AppColors.bgCard,
          border: Border.all(
            color: isOn
                ? AppColors.teal.withOpacity(0.3)
                : const Color(0xFF1E3050),
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isOn
                          ? AppColors.teal.withOpacity(0.15)
                          : AppColors.bgSurface,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.videocam_rounded,
                      color: isOn ? AppColors.teal : AppColors.textMuted,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(device.name,
                            style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 4),
                        StatusBadge(status: device.status),
                      ],
                    ),
                  ),
                  // Live badge
                  if (isOn)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.statusErr,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        '● LIVE',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  const SizedBox(width: 8),
                  Icon(
                    _expanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
            // Expanded camera feed
            AnimatedCrossFade(
              duration: const Duration(milliseconds: 300),
              crossFadeState: _expanded
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              firstChild: const SizedBox.shrink(),
              secondChild: Column(
                children: [
                  const Divider(height: 1),
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                            bottom: Radius.circular(14)),
                        child: isOn
                            ? Image.network(
                                feedUrl,
                                fit: BoxFit.cover,
                                width: double.infinity,
                                height: 180,
                                errorBuilder: (_, __, ___) => _Placeholder(),
                                loadingBuilder: (ctx, child, prog) {
                                  if (prog == null) return child;
                                  return const SizedBox(
                                    height: 180,
                                    child: Center(
                                      child: CircularProgressIndicator(
                                          color: AppColors.teal),
                                    ),
                                  );
                                },
                              )
                            : _Placeholder(),
                      ),
                      // Timestamp overlay
                      Positioned(
                        bottom: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.6),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            _currentTimestamp(),
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 10,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _currentTimestamp() {
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:'
        '${now.minute.toString().padLeft(2, '0')}:'
        '${now.second.toString().padLeft(2, '0')}';
  }
}

class _Placeholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 180,
      color: AppColors.bgSurface,
      child: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.videocam_off_rounded,
                color: AppColors.textMuted, size: 36),
            SizedBox(height: 8),
            Text('Camera Offline',
                style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
