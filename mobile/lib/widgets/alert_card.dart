// lib/widgets/alert_card.dart
import 'package:flutter/material.dart';
import '../models/alert.dart';
import '../providers/alerts_provider.dart';
import '../theme/app_theme.dart';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AlertCard extends ConsumerWidget {
  final SmartHomeAlert alert;
  const AlertCard({super.key, required this.alert});

  Color get _severityColor {
    switch (alert.severity) {
      case AlertSeverity.INFO:     return AppColors.teal;
      case AlertSeverity.WARNING:  return AppColors.warning;
      case AlertSeverity.CRITICAL: return AppColors.statusErr;
    }
  }

  IconData get _severityIcon {
    switch (alert.severity) {
      case AlertSeverity.INFO:     return Icons.info_rounded;
      case AlertSeverity.WARNING:  return Icons.warning_rounded;
      case AlertSeverity.CRITICAL: return Icons.dangerous_rounded;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = _severityColor;
    return Dismissible(
      key: Key(alert.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: AppColors.statusErr.withOpacity(0.15),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete_outline_rounded,
            color: AppColors.statusErr),
      ),
      onDismissed: (_) => AlertService.deleteAlert(alert.id),
      child: GestureDetector(
        onTap: () => AlertService.markAsRead(alert.id),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: alert.read
                ? AppColors.bgCard
                : color.withOpacity(0.05),
            border: Border.all(
              color: alert.read
                  ? const Color(0xFF1E3050)
                  : color.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(_severityIcon, color: color, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            alert.deviceName,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        Text(
                          DateFormat('HH:mm').format(alert.timestamp),
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      alert.message,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              if (!alert.read)
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(left: 8, top: 4),
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
