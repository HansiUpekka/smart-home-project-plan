// lib/widgets/device_tiles/outlet_tile.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/device.dart';
import '../../providers/devices_provider.dart';
import '../../theme/app_theme.dart';
import '../status_badge.dart';

class OutletTile extends ConsumerWidget {
  final Device device;
  const OutletTile({super.key, required this.device});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOn = device.status == DeviceStatus.ON;
    final isError = device.status == DeviceStatus.ERROR;
    final isDisc = device.status == DeviceStatus.DISCONNECTED;
    final isInteractive = !isError && !isDisc;

    return GestureDetector(
      onTap: isInteractive
          ? () => DeviceService.toggleDevice(device)
          : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: isOn
              ? LinearGradient(
                  colors: [
                    AppColors.teal.withOpacity(0.15),
                    AppColors.bgCard,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: isOn ? null : AppColors.bgCard,
          border: Border.all(
            color: isOn
                ? AppColors.teal.withOpacity(0.4)
                : isError
                    ? AppColors.statusErr.withOpacity(0.4)
                    : const Color(0xFF1E3050),
            width: 1.5,
          ),
          boxShadow: isOn
              ? [
                  BoxShadow(
                    color: AppColors.teal.withOpacity(0.1),
                    blurRadius: 12,
                    spreadRadius: 0,
                  ),
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Icon
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isOn
                        ? AppColors.teal.withOpacity(0.15)
                        : AppColors.bgSurface,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.power_rounded,
                    color: isOn ? AppColors.teal : AppColors.textMuted,
                    size: 22,
                  ),
                ),
                // Toggle switch
                Transform.scale(
                  scale: 0.8,
                  child: Switch(
                    value: isOn,
                    onChanged: isInteractive
                        ? (_) => DeviceService.toggleDevice(device)
                        : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              device.name,
              style: Theme.of(context).textTheme.titleLarge,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            StatusBadge(status: device.status),
          ],
        ),
      ),
    );
  }
}
