// lib/screens/alerts_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../main.dart';
import '../providers/alerts_provider.dart';
import '../providers/demo_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/alert_card.dart';

class AlertsScreen extends ConsumerWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alertsAsync = kDemoMode
        ? AsyncValue.data(ref.watch(demoAlertsProvider))
        : ref.watch(alertsProvider);
    final unread = kDemoMode
        ? ref.watch(demoUnreadCountProvider)
        : ref.watch(unreadAlertsCountProvider);

    return Container(
      decoration: const BoxDecoration(gradient: AppColors.bgGradient),
      child: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Alerts',
                          style: Theme.of(context).textTheme.headlineLarge),
                      if (unread > 0)
                        Text(
                          '$unread unread',
                          style: const TextStyle(
                              color: AppColors.warning, fontSize: 13),
                        ),
                    ],
                  ),
                  const Spacer(),
                  if (unread > 0)
                    TextButton.icon(
                      onPressed: () => AlertService.markAllAsRead(),
                      icon: const Icon(Icons.done_all_rounded,
                          size: 16, color: AppColors.teal),
                      label: const Text('Mark all read',
                          style: TextStyle(
                              color: AppColors.teal, fontSize: 13)),
                    ),
                ],
              ),
            ),
            // Alert list
            Expanded(
              child: alertsAsync.when(
                data: (alerts) => alerts.isEmpty
                    ? const _EmptyAlerts()
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: alerts.length,
                        itemBuilder: (_, i) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: AlertCard(alert: alerts[i]),
                        ),
                      ),
                loading: () => const Center(
                  child: CircularProgressIndicator(color: AppColors.teal),
                ),
                error: (e, _) => Center(child: Text('Error: $e')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyAlerts extends StatelessWidget {
  const _EmptyAlerts();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.statusOn.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.notifications_off_rounded,
                size: 48, color: AppColors.statusOn),
          ),
          const SizedBox(height: 16),
          const Text(
            'All clear!',
            style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          const Text(
            'No alerts at the moment.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
