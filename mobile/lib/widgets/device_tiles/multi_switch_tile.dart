// lib/widgets/device_tiles/multi_switch_tile.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/device.dart';
import '../../providers/devices_provider.dart';
import '../../theme/app_theme.dart';
import '../status_badge.dart';

class MultiSwitchTile extends ConsumerStatefulWidget {
  final Device device;
  const MultiSwitchTile({super.key, required this.device});

  @override
  ConsumerState<MultiSwitchTile> createState() => _MultiSwitchTileState();
}

class _MultiSwitchTileState extends ConsumerState<MultiSwitchTile>
    with SingleTickerProviderStateMixin {
  bool _expanded = false;
  late AnimationController _expandCtrl;
  late Animation<double> _expandAnim;

  @override
  void initState() {
    super.initState();
    _expandCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _expandAnim = CurvedAnimation(
      parent: _expandCtrl,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _expandCtrl.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() => _expanded = !_expanded);
    if (_expanded) {
      _expandCtrl.forward();
    } else {
      _expandCtrl.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final device = widget.device;
    final activeCount =
        device.switches.where((s) => s.status == DeviceStatus.ON).length;

    return GestureDetector(
      onTap: _toggle,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: AppColors.bgCard,
          border: Border.all(
            color: activeCount > 0
                ? AppColors.blue.withOpacity(0.4)
                : const Color(0xFF1E3050),
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: activeCount > 0
                              ? AppColors.blue.withOpacity(0.15)
                              : AppColors.bgSurface,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.toggle_on_rounded,
                          color: activeCount > 0
                              ? AppColors.blue
                              : AppColors.textMuted,
                          size: 22,
                        ),
                      ),
                      Row(
                        children: [
                          if (activeCount > 0)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.blue.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '$activeCount/${device.switches.length} ON',
                                style: TextStyle(
                                  color: AppColors.blue,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          const SizedBox(width: 8),
                          AnimatedRotation(
                            turns: _expanded ? 0.5 : 0,
                            duration: const Duration(milliseconds: 300),
                            child: const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: AppColors.textSecondary,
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
                  Text(
                    '${device.switches.length}-switch gang unit',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            // Expandable switch rows
            SizeTransition(
              sizeFactor: _expandAnim,
              child: Column(
                children: [
                  const Divider(height: 1),
                  ...device.switches.map((sw) => _SwitchRow(
                        device: device,
                        sw: sw,
                      )),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SwitchRow extends ConsumerWidget {
  final Device device;
  final DeviceSwitch sw;
  const _SwitchRow({required this.device, required this.sw});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOn = sw.status == DeviceStatus.ON;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isOn ? AppColors.statusOn : AppColors.statusOff,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(sw.name,
                style: Theme.of(context).textTheme.bodyLarge),
          ),
          Transform.scale(
            scale: 0.75,
            child: Switch(
              value: isOn,
              activeColor: AppColors.blue,
              onChanged: (_) =>
                  DeviceService.toggleSwitch(device, sw),
            ),
          ),
        ],
      ),
    );
  }
}
