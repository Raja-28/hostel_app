class FloorModel {
  final String id;
  final String name;

  FloorModel({required this.id, required this.name});

  // Factory constructor to create a FloorModel from JSON
  factory FloorModel.fromJson(Map<String, dynamic> json) {
    return FloorModel(
      id: json['floor_id'].toString(), // e.g., '1'
      name: json['floor_name'], // e.g., 'Floor 1'
    );
  }
}
