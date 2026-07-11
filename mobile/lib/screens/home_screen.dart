// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/device.dart';
import '../providers/devices_provider.dart';
import '../providers/floors_provider.dart';
import '../providers/alerts_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/device_tile.dart';
import 'floor_plan_screen.dart';
import 'alerts_screen.dart';
import 'usage_report_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _navIndex = 0;

  static const _navItems = [
    BottomNavigationBarItem(
      icon: Icon(Icons.home_rounded),
      label: 'Home',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.map_rounded),
      label: 'Floor Plan',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.bar_chart_rounded),
      label: 'Reports',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.notifications_rounded),
      label: 'Alerts',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final unread = ref.watch(unreadAlertsCountProvider);

    Widget body;
    switch (_navIndex) {
      case 0:
        body = const _DashboardTab();
        break;
      case 1:
        body = const FloorPlanScreen();
        break;
      case 2:
        body = const UsageReportScreen();
        break;
      case 3:
        body = const AlertsScreen();
        break;
      default:
        body = const _DashboardTab();
    }

    return Scaffold(
      body: body,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Color(0xFF1E3050), width: 1)),
        ),
        child: BottomNavigationBar(
          currentIndex: _navIndex,
          onTap: (i) => setState(() => _navIndex = i),
          items: _navItems.map((item) {
            final isAlerts = _navItems.indexOf(item) == 3;
            if (isAlerts && unread > 0) {
              return BottomNavigationBarItem(
                icon: Badge(
                  label: Text('$unread'),
                  child: item.icon,
                ),
                label: item.label,
              );
            }
            return item;
          }).toList(),
        ),
      ),
    );
  }
}

// ─── Dashboard Tab ────────────────────────────────────────────────────────────
class _DashboardTab extends ConsumerWidget {
  const _DashboardTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final floorsAsync = ref.watch(floorsProvider);
    final devicesAsync = ref.watch(devicesProvider);

    return Container(
      decoration: const BoxDecoration(gradient: AppColors.bgGradient),
      child: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Smart Home',
                                style: Theme.of(context)
                                    .textTheme
                                    .displayMedium
                                    ?.copyWith(
                                      foreground: Paint()
                                        ..shader = const LinearGradient(
                                          colors: [
                                            AppColors.teal,
                                            AppColors.blue
                                          ],
                                        ).createShader(
                                          const Rect.fromLTWH(0, 0, 200, 40),
                                        ),
                                    ),
                              ),
                              Text(
                                'Monitoring & Control',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.bgCard,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: const Color(0xFF1E3050)),
                          ),
                          child: const Icon(Icons.home_rounded,
                              color: AppColors.teal),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    // Summary stats row
                    devicesAsync.when(
                      data: (devices) => _StatRow(devices: devices),
                      loading: () => const SizedBox(height: 70),
                      error: (_, __) => const SizedBox.shrink(),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
            // Floor sections with devices
            floorsAsync.when(
              data: (floors) => SliverList(
                delegate: SliverChildBuilderDelegate(
                  (ctx, i) {
                    final floor = floors[i];
                    return _FloorSection(floorId: floor.id, floorName: floor.name);
                  },
                  childCount: floors.length,
                ),
              ),
              loading: () => const SliverFillRemaining(
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.teal),
                ),
              ),
              error: (e, _) => SliverToBoxAdapter(
                child: Center(child: Text('Error: $e')),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final List<Device> devices;
  const _StatRow({required this.devices});

  @override
  Widget build(BuildContext context) {
    final onCount = devices.where((d) => d.status == DeviceStatus.ON).length;
    final errCount = devices
        .where((d) =>
            d.status == DeviceStatus.ERROR ||
            d.status == DeviceStatus.DISCONNECTED)
        .length;
    final ironOn = devices
        .where((d) => d.type == DeviceType.IRON && d.status == DeviceStatus.ON)
        .length;

    return Row(
      children: [
        _StatCard(
          label: 'Active',
          value: '$onCount',
          icon: Icons.power_rounded,
          color: AppColors.statusOn,
        ),
        const SizedBox(width: 10),
        _StatCard(
          label: 'Issues',
          value: '$errCount',
          icon: Icons.warning_rounded,
          color: errCount > 0 ? AppColors.statusErr : AppColors.textMuted,
        ),
        const SizedBox(width: 10),
        _StatCard(
          label: 'Irons ON',
          value: '$ironOn',
          icon: Icons.iron_rounded,
          color: ironOn > 0 ? AppColors.danger : AppColors.textMuted,
        ),
        const SizedBox(width: 10),
        _StatCard(
          label: 'Total',
          value: '${devices.length}',
          icon: Icons.devices_rounded,
          color: AppColors.blue,
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _StatCard(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 4),
            Text(value,
                style: TextStyle(
                    color: color,
                    fontSize: 18,
                    fontWeight: FontWeight.w700)),
            Text(label,
                style: const TextStyle(
                    color: AppColors.textMuted, fontSize: 10)),
          ],
        ),
      ),
    );
  }
}

class _FloorSection extends ConsumerWidget {
  final String floorId;
  final String floorName;
  const _FloorSection({required this.floorId, required this.floorName});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final devicesAsync = ref.watch(devicesByFloorProvider(floorId));

    return devicesAsync.when(
      data: (devices) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  floorName,
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(color: AppColors.textPrimary),
                ),
                const Spacer(),
                Text(
                  '${devices.length} devices',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: devices.any(
                          (d) =>
                              d.type == DeviceType.CAMERA ||
                              d.type == DeviceType.MULTI_SWITCH)
                      ? 0.95
                      : 1.15,
              ),
              itemCount: devices.length,
              itemBuilder: (_, i) => DeviceTile(device: devices[i]),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
      loading: () => const SizedBox(height: 80),
      error: (e, _) => Text('Error: $e'),
    );
  }
}
