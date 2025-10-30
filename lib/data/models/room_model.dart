class RoomModel {
  final String id;
  final String name;

  RoomModel({required this.id, required this.name});

  factory RoomModel.fromJson(Map<String, dynamic> json) {
    return RoomModel(
      id: json['room_id'].toString(),
      name: json['room_name'],
    );
  }
}