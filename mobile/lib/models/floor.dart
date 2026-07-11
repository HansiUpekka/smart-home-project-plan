// lib/models/floor.dart
class Floor {
  final String id;
  final String name;
  final String planImageAsset; // asset path or network URL
  final int gridRows;
  final int gridCols;

  const Floor({
    required this.id,
    required this.name,
    required this.planImageAsset,
    this.gridRows = 10,
    this.gridCols = 10,
  });

  factory Floor.fromMap(String id, Map<dynamic, dynamic> map) {
    return Floor(
      id: id,
      name: map['name'] as String? ?? 'Floor',
      planImageAsset: map['plan_image'] as String? ?? 'assets/floor_plans/ground_floor.png',
      gridRows: (map['grid_rows'] as int?) ?? 10,
      gridCols: (map['grid_cols'] as int?) ?? 10,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'plan_image': planImageAsset,
        'grid_rows': gridRows,
        'grid_cols': gridCols,
      };
}
