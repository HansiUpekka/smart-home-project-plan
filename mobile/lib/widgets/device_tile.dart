// lib/widgets/device_tile.dart
// Factory widget that dispatches to the correct tile based on DeviceType
import 'package:flutter/material.dart';
import '../models/device.dart';
import 'device_tiles/outlet_tile.dart';
import 'device_tiles/multi_switch_tile.dart';
import 'device_tiles/iron_tile.dart';
import 'device_tiles/light_tile.dart';
import 'device_tiles/camera_tile.dart';

class DeviceTile extends StatelessWidget {
  final Device device;
  const DeviceTile({super.key, required this.device});

  @override
  Widget build(BuildContext context) {
    switch (device.type) {
      case DeviceType.OUTLET:
        return OutletTile(device: device);
      case DeviceType.MULTI_SWITCH:
        return MultiSwitchTile(device: device);
      case DeviceType.IRON:
        return IronTile(device: device);
      case DeviceType.LIGHT:
        return LightTile(device: device);
      case DeviceType.CAMERA:
        return CameraTile(device: device);
    }
  }
}
