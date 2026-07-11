// lib/widgets/status_badge.dart
import 'package:flutter/material.dart';
import '../models/device.dart';
import '../theme/app_theme.dart';

class StatusBadge extends StatelessWidget {
  final DeviceStatus status;
  final bool showLabel;
  final double size;

  const StatusBadge({
    super.key,
    required this.status,
    this.showLabel = true,
    this.size = 8,
  });

  Color get _color {
    switch (status) {
      case DeviceStatus.ON:         return AppColors.statusOn;
      case DeviceStatus.OFF:        return AppColors.statusOff;
      case DeviceStatus.ERROR:      return AppColors.statusErr;
      case DeviceStatus.DISCONNECTED: return AppColors.statusDisc;
    }
  }

  String get _label {
    switch (status) {
      case DeviceStatus.ON:           return 'ON';
      case DeviceStatus.OFF:          return 'OFF';
      case DeviceStatus.ERROR:        return 'ERROR';
      case DeviceStatus.DISCONNECTED: return 'DISCONNECTED';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Pulsing dot for ON status
        if (status == DeviceStatus.ON)
          _PulsingDot(color: _color, size: size)
        else
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: _color,
              shape: BoxShape.circle,
            ),
          ),
        if (showLabel) ...[
          const SizedBox(width: 6),
          Text(
            _label,
            style: TextStyle(
              color: _color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ],
    );
  }
}

class _PulsingDot extends StatefulWidget {
  final Color color;
  final double size;
  const _PulsingDot({required this.color, required this.size});

  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _anim = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          color: widget.color.withOpacity(_anim.value),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: widget.color.withOpacity(0.5 * _anim.value),
              blurRadius: 6,
              spreadRadius: 2,
            ),
          ],
        ),
      ),
    );
  }
}
