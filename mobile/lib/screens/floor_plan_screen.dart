// lib/screens/floor_plan_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/device.dart';
import '../models/floor.dart';
import '../providers/floors_provider.dart';
import '../providers/devices_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/floor_plan_overlay.dart';
import '../widgets/device_tile.dart';

class FloorPlanScreen extends ConsumerStatefulWidget {
  const FloorPlanScreen({super.key});

  @override
  ConsumerState<FloorPlanScreen> createState() => _FloorPlanScreenState();
}

class _FloorPlanScreenState extends ConsumerState<FloorPlanScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  bool _showGrid = false;
  Device? _selectedDevice;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  void _onDeviceTap(Device device) {
    setState(() => _selectedDevice = device);
    _showDeviceSheet(device);
  }

  void _showDeviceSheet(Device device) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _DeviceDetailSheet(device: device),
    );
  }

  @override
  Widget build(BuildContext context) {
    final floorsAsync = ref.watch(floorsProvider);

    return floorsAsync.when(
      data: (floors) {
        if (floors.length > _tabCtrl.length) {
          // Rebuild TabController if floor count changes
        }
        return Scaffold(
          backgroundColor: AppColors.bgDeep,
          body: SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Row(
                    children: [
                      Text('Floor Plans',
                          style: Theme.of(context).textTheme.headlineLarge),
                      const Spacer(),
                      // Grid toggle
                      GestureDetector(
                        onTap: () => setState(() => _showGrid = !_showGrid),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: _showGrid
                                ? AppColors.teal.withOpacity(0.15)
                                : AppColors.bgCard,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: _showGrid
                                  ? AppColors.teal.withOpacity(0.4)
                                  : const Color(0xFF1E3050),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.grid_on_rounded,
                                  size: 16,
                                  color: _showGrid
                                      ? AppColors.teal
                                      : AppColors.textMuted),
                              const SizedBox(width: 4),
                              Text(
                                'Grid',
                                style: TextStyle(
                                  color: _showGrid
                                      ? AppColors.teal
                                      : AppColors.textMuted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                // Tab bar
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: AppColors.bgCard,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF1E3050)),
                  ),
                  child: TabBar(
                    controller: _tabCtrl,
                    tabs: floors
                        .map((f) => Tab(text: f.name))
                        .toList(),
                    indicator: BoxDecoration(
                      color: AppColors.teal.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: AppColors.teal.withOpacity(0.4)),
                    ),
                    labelColor: AppColors.teal,
                    unselectedLabelColor: AppColors.textSecondary,
                    dividerColor: Colors.transparent,
                    indicatorSize: TabBarIndicatorSize.tab,
                  ),
                ),
                const SizedBox(height: 12),
                // Floor plan tabs
                Expanded(
                  child: TabBarView(
                    controller: _tabCtrl,
                    children: floors
                        .map((floor) => _FloorTab(
                              floor: floor,
                              showGrid: _showGrid,
                              onDeviceTap: _onDeviceTap,
                            ))
                        .toList(),
                  ),
                ),
              ],
            ),
          ),
        );
      },
      loading: () => const Scaffold(
        backgroundColor: AppColors.bgDeep,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.teal),
        ),
      ),
      error: (e, _) => Scaffold(
        body: Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _FloorTab extends ConsumerWidget {
  final Floor floor;
  final bool showGrid;
  final Function(Device) onDeviceTap;

  const _FloorTab({
    required this.floor,
    required this.showGrid,
    required this.onDeviceTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final devicesAsync = ref.watch(devicesByFloorProvider(floor.id));

    return devicesAsync.when(
      data: (devices) => InteractiveViewer(
        minScale: 0.5,
        maxScale: 4.0,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Floor plan image
                Image.asset(
                  floor.planImageAsset,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: const Color(0xFF0A1525),
                    child: const Center(
                      child: Text(
                        'Floor plan image not found.\nAdd to assets/floor_plans/',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.textMuted),
                      ),
                    ),
                  ),
                ),
                // Overlay
                FloorPlanOverlay(
                  devices: devices,
                  gridRows: floor.gridRows,
                  gridCols: floor.gridCols,
                  showGrid: showGrid,
                  onDeviceTap: onDeviceTap,
                ),
              ],
            ),
          ),
        ),
      ),
      loading: () => const Center(
        child: CircularProgressIndicator(color: AppColors.teal),
      ),
      error: (e, _) => Center(child: Text('$e')),
    );
  }
}

class _DeviceDetailSheet extends StatelessWidget {
  final Device device;
  const _DeviceDetailSheet({required this.device});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.55,
      minChildSize: 0.3,
      maxChildSize: 0.85,
      builder: (_, controller) => Container(
        decoration: const BoxDecoration(
          color: AppColors.bgPanel,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            // Handle
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.textMuted,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 12),
            // Type chip
            Chip(
              avatar: const Icon(Icons.devices_other_rounded,
                  size: 14, color: AppColors.teal),
              label: Text(device.type.label),
              backgroundColor: AppColors.teal.withOpacity(0.1),
              side: BorderSide(color: AppColors.teal.withOpacity(0.3)),
              labelStyle:
                  const TextStyle(color: AppColors.teal, fontSize: 12),
            ),
            const SizedBox(height: 8),
            // Device tile
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: DeviceTile(device: device),
            ),
            const SizedBox(height: 12),
            // Grid position info
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.bgSurface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFF1E3050)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _InfoItem(
                        label: 'Grid X', value: device.gridX.toString()),
                    _InfoItem(
                        label: 'Grid Y', value: device.gridY.toString()),
                    _InfoItem(
                        label: 'Floor', value: device.floorId),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  final String label;
  final String value;
  const _InfoItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 14)),
        Text(label,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
      ],
    );
  }
}
