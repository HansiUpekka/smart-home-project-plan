// lib/providers/floors_provider.dart
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/floor.dart';

final floorsProvider = StreamProvider<List<Floor>>((ref) {
  final ref2 = FirebaseDatabase.instance.ref('floors');
  return ref2.onValue.map((event) {
    final data = event.snapshot.value;
    if (data == null) return _defaultFloors;
    final map = data as Map<dynamic, dynamic>;
    return map.entries
        .map((e) => Floor.fromMap(e.key as String,
            e.value as Map<dynamic, dynamic>))
        .toList();
  });
});

/// Pre-seeded floors used if the database is empty
final List<Floor> _defaultFloors = [
  const Floor(
    id: 'floor_1',
    name: 'Ground Floor',
    planImageAsset: 'assets/floor_plans/ground_floor.png',
    gridRows: 10,
    gridCols: 10,
  ),
  const Floor(
    id: 'floor_2',
    name: 'Upper Floor',
    planImageAsset: 'assets/floor_plans/upper_floor.png',
    gridRows: 10,
    gridCols: 10,
  ),
];

/// Seeds the Firebase database with default floor and device data if empty.
Future<void> seedDatabase() async {
  final floorsRef = FirebaseDatabase.instance.ref('floors');
  final snapshot = await floorsRef.get();
  if (snapshot.exists) return; // Already seeded

  // Seed floors
  for (final floor in _defaultFloors) {
    await floorsRef.child(floor.id).set(floor.toMap());
  }

  // Seed devices
  final devicesRef = FirebaseDatabase.instance.ref('devices');
  final seedDevices = [
    // Ground Floor devices
    {
      'floor_id': 'floor_1', 'name': 'Living Room Light', 'type': 'LIGHT',
      'grid_x': 2.5, 'grid_y': 3.0, 'status': 'OFF',
      'auto_schedule': {'on_time': '18:00', 'off_time': '23:00'},
    },
    {
      'floor_id': 'floor_1', 'name': 'TV Outlet', 'type': 'OUTLET',
      'grid_x': 3.5, 'grid_y': 4.0, 'status': 'ON',
    },
    {
      'floor_id': 'floor_1', 'name': 'Clothes Iron', 'type': 'IRON',
      'grid_x': 5.0, 'grid_y': 6.0, 'status': 'OFF',
      'max_on_duration': 1800,
    },
    {
      'floor_id': 'floor_1', 'name': 'Kitchen Switches', 'type': 'MULTI_SWITCH',
      'grid_x': 7.0, 'grid_y': 2.0, 'status': 'OFF',
      'switches': {
        'sw1': {'name': 'Cooker Hood', 'status': 'OFF'},
        'sw2': {'name': 'Counter Lights', 'status': 'OFF'},
        'sw3': {'name': 'Dishwasher', 'status': 'OFF'},
      },
    },
    {
      'floor_id': 'floor_1', 'name': 'Front Door Camera', 'type': 'CAMERA',
      'grid_x': 0.5, 'grid_y': 5.0, 'status': 'ON',
      'camera_uri': 'https://picsum.photos/seed/cam1/640/360',
    },
    // Upper Floor devices
    {
      'floor_id': 'floor_2', 'name': 'Master Bedroom Light', 'type': 'LIGHT',
      'grid_x': 2.0, 'grid_y': 2.0, 'status': 'OFF',
      'auto_schedule': {'on_time': '20:00', 'off_time': '06:00'},
    },
    {
      'floor_id': 'floor_2', 'name': 'Study Outlet', 'type': 'OUTLET',
      'grid_x': 7.5, 'grid_y': 6.0, 'status': 'OFF',
    },
    {
      'floor_id': 'floor_2', 'name': 'Hallway Camera', 'type': 'CAMERA',
      'grid_x': 5.0, 'grid_y': 4.0, 'status': 'ON',
      'camera_uri': 'https://picsum.photos/seed/cam2/640/360',
    },
    {
      'floor_id': 'floor_2', 'name': 'Bedroom Switches', 'type': 'MULTI_SWITCH',
      'grid_x': 1.5, 'grid_y': 5.0, 'status': 'OFF',
      'switches': {
        'sw1': {'name': 'Ceiling Fan', 'status': 'OFF'},
        'sw2': {'name': 'Bedside Lamp', 'status': 'OFF'},
      },
    },
  ];

  for (final d in seedDevices) {
    await devicesRef.push().set(d);
  }
}
