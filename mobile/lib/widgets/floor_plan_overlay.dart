// lib/widgets/floor_plan_overlay.dart
import 'package:flutter/material.dart';
import '../models/device.dart';
import '../theme/app_theme.dart';

class FloorPlanOverlay extends StatelessWidget {
  final List<Device> devices;
  final int gridRows;
  final int gridCols;
  final bool showGrid;
  final Function(Device)? onDeviceTap;

  const FloorPlanOverlay({
    super.key,
    required this.devices,
    this.gridRows = 10,
    this.gridCols = 10,
    this.showGrid = false,
    this.onDeviceTap,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cellW = constraints.maxWidth / gridCols;
        final cellH = constraints.maxHeight / gridRows;

        return Stack(
          children: [
            // Grid overlay
            if (showGrid)
              CustomPaint(
                size: Size(constraints.maxWidth, constraints.maxHeight),
                painter: _GridPainter(rows: gridRows, cols: gridCols),
              ),
            // Device pins
            ...devices.map((device) {
              final x = device.gridX * cellW;
              final y = device.gridY * cellH;
              return Positioned(
                left: x - 18,
                top: y - 18,
                child: _DevicePin(
                  device: device,
                  onTap: () => onDeviceTap?.call(device),
                ),
              );
            }),
          ],
        );
      },
    );
  }
}

class _DevicePin extends StatefulWidget {
  final Device device;
  final VoidCallback onTap;
  const _DevicePin({required this.device, required this.onTap});

  @override
  State<_DevicePin> createState() => _DevicePinState();
}

class _DevicePinState extends State<_DevicePin>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 1.6).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOut),
    );
    if (widget.device.status == DeviceStatus.ON) {
      _ctrl.repeat(reverse: false);
    }
  }

  @override
  void didUpdateWidget(_DevicePin old) {
    super.didUpdateWidget(old);
    if (widget.device.status == DeviceStatus.ON) {
      _ctrl.repeat();
    } else {
      _ctrl.stop();
      _ctrl.reset();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Color get _pinColor {
    switch (widget.device.status) {
      case DeviceStatus.ON:           return AppColors.statusOn;
      case DeviceStatus.OFF:          return AppColors.textMuted;
      case DeviceStatus.ERROR:        return AppColors.statusErr;
      case DeviceStatus.DISCONNECTED: return AppColors.statusDisc;
    }
  }

  IconData get _pinIcon {
    switch (widget.device.type) {
      case DeviceType.OUTLET:      return Icons.power_rounded;
      case DeviceType.MULTI_SWITCH: return Icons.toggle_on_rounded;
      case DeviceType.IRON:        return Icons.iron_rounded;
      case DeviceType.LIGHT:       return Icons.lightbulb_rounded;
      case DeviceType.CAMERA:      return Icons.videocam_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _pinColor;
    return GestureDetector(
      onTap: widget.onTap,
      child: SizedBox(
        width: 36,
        height: 36,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Ripple ring for ON state
            if (widget.device.status == DeviceStatus.ON)
              AnimatedBuilder(
                animation: _scaleAnim,
                builder: (_, __) => Opacity(
                  opacity: (1.6 - _scaleAnim.value).clamp(0.0, 0.6),
                  child: Transform.scale(
                    scale: _scaleAnim.value,
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: color, width: 2),
                      ),
                    ),
                  ),
                ),
              ),
            // Pin body
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withOpacity(0.2),
                border: Border.all(color: color, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.4),
                    blurRadius: 6,
                  ),
                ],
              ),
              child: Icon(_pinIcon, color: color, size: 15),
            ),
          ],
        ),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  final int rows;
  final int cols;
  _GridPainter({required this.rows, required this.cols});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF1E3050).withOpacity(0.5)
      ..strokeWidth = 0.5;

    final cellW = size.width / cols;
    final cellH = size.height / rows;

    for (int i = 0; i <= cols; i++) {
      canvas.drawLine(Offset(i * cellW, 0), Offset(i * cellW, size.height), paint);
    }
    for (int j = 0; j <= rows; j++) {
      canvas.drawLine(Offset(0, j * cellH), Offset(size.width, j * cellH), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
