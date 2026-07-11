import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../main.dart';
import '../models/usage_log.dart';
import '../providers/usage_logs_provider.dart';
import '../providers/demo_providers.dart';
import '../theme/app_theme.dart';

class UsageReportScreen extends ConsumerWidget {
  const UsageReportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logsAsync = kDemoMode
        ? AsyncValue.data(ref.watch(demoLogsProvider))
        : ref.watch(usageLogsProvider);
    final dailyUsage = kDemoMode
        ? ref.watch(demoDailyUsageProvider)
        : ref.watch(dailyUsageProvider);

    return Container(
      decoration: const BoxDecoration(gradient: AppColors.bgGradient),
      child: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Usage Reports',
                        style: Theme.of(context).textTheme.headlineLarge),
                    Text(
                      DateFormat('EEEE, d MMMM y').format(DateTime.now()),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 20),
                    // Bar chart
                    _UsageBarChart(dailyUsage: dailyUsage),
                    const SizedBox(height: 24),
                    Text('Recent Activity',
                        style: Theme.of(context).textTheme.headlineSmall),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
            // Log list
            logsAsync.when(
              data: (logs) => SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, i) => Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                    child: _LogRow(log: logs[i]),
                  ),
                  childCount: logs.length,
                ),
              ),
              loading: () => const SliverFillRemaining(
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.teal),
                ),
              ),
              error: (e, _) => SliverToBoxAdapter(
                child: Center(child: Text('$e')),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }
}

class _UsageBarChart extends StatelessWidget {
  final Map<String, double> dailyUsage;
  const _UsageBarChart({required this.dailyUsage});

  @override
  Widget build(BuildContext context) {
    final entries = dailyUsage.entries.toList();

    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.bar_chart_rounded,
                  color: AppColors.teal, size: 18),
              const SizedBox(width: 8),
              Text(
                "Today's Usage (hours)",
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 160,
            child: entries.isEmpty
                ? const Center(
                    child: Text(
                      'No usage data yet.\nToggle some devices to see charts.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                  )
                : BarChart(
                    BarChartData(
                      barGroups: entries.asMap().entries.map((e) {
                        final colors = [
                          AppColors.teal,
                          AppColors.blue,
                          AppColors.danger,
                          AppColors.warning,
                          AppColors.statusOn,
                        ];
                        return BarChartGroupData(
                          x: e.key,
                          barRods: [
                            BarChartRodData(
                              toY: e.value.value.clamp(0.0, 24.0),
                              color: colors[e.key % colors.length],
                              width: 16,
                              borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(4)),
                            ),
                          ],
                        );
                      }).toList(),
                      titlesData: FlTitlesData(
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 28,
                            getTitlesWidget: (v, _) => Text(
                              v.toStringAsFixed(0),
                              style: const TextStyle(
                                  color: AppColors.textMuted, fontSize: 10),
                            ),
                          ),
                        ),
                        rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 32,
                            getTitlesWidget: (v, _) {
                              final idx = v.toInt();
                              if (idx >= entries.length) {
                                return const SizedBox.shrink();
                              }
                              final name = entries[idx].key;
                              final shortName = name.length > 8
                                  ? '${name.substring(0, 7)}…'
                                  : name;
                              return Transform.rotate(
                                angle: -0.4,
                                child: Text(
                                  shortName,
                                  style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 9),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      gridData: FlGridData(
                        show: true,
                        horizontalInterval: 1,
                        getDrawingHorizontalLine: (_) => const FlLine(
                          color: Color(0xFF1E3050),
                          strokeWidth: 1,
                        ),
                        drawVerticalLine: false,
                      ),
                      borderData: FlBorderData(show: false),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _LogRow extends StatelessWidget {
  final UsageLog log;
  const _LogRow({required this.log});

  Color get _eventColor {
    switch (log.event) {
      case UsageEvent.ON:
      case UsageEvent.SCHEDULE_ON:
        return AppColors.statusOn;
      case UsageEvent.OFF:
      case UsageEvent.SCHEDULE_OFF:
        return AppColors.statusOff;
      case UsageEvent.AUTO_OFF:
        return AppColors.warning;
      case UsageEvent.SAFETY_CUTOFF:
        return AppColors.statusErr;
    }
  }

  IconData get _eventIcon {
    switch (log.event) {
      case UsageEvent.ON:           return Icons.power_rounded;
      case UsageEvent.OFF:          return Icons.power_off_rounded;
      case UsageEvent.AUTO_OFF:     return Icons.timer_off_rounded;
      case UsageEvent.SAFETY_CUTOFF: return Icons.security_rounded;
      case UsageEvent.SCHEDULE_ON:  return Icons.schedule_rounded;
      case UsageEvent.SCHEDULE_OFF: return Icons.schedule_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _eventColor;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF1E3050)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(_eventIcon, color: color, size: 14),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  log.deviceName,
                  style: const TextStyle(
                      color: AppColors.textPrimary, fontSize: 13),
                ),
                if (log.durationSeconds != null)
                  Text(
                    'Duration: ${log.formattedDuration}',
                    style: const TextStyle(
                        color: AppColors.textMuted, fontSize: 11),
                  ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                log.event.name.replaceAll('_', ' '),
                style: TextStyle(
                    color: color,
                    fontSize: 11,
                    fontWeight: FontWeight.w600),
              ),
              Text(
                DateFormat('HH:mm').format(log.timestamp),
                style: const TextStyle(
                    color: AppColors.textMuted, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
