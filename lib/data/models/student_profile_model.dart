class StudentProfileModel {
  final String id;
  final String name;
  final String rollNo;
  final String roomName;
  final String guardianName;
  final String guardianPhone;
  final double attendancePercentage;
  final List<dynamic> leaveHistory;

  StudentProfileModel({
    required this.id,
    required this.name,
    required this.rollNo,
    required this.roomName,
    required this.guardianName,
    required this.guardianPhone,
    required this.attendancePercentage,
    required this.leaveHistory,
  });

  factory StudentProfileModel.fromJson(Map<String, dynamic> json) {
    return StudentProfileModel(
      id: json['student_id'].toString(),
      name: json['student_name'],
      rollNo: json['roll_no'],
      roomName: json['room_name'],
      guardianName: json['guardian_name'],
      guardianPhone: json['guardian_phone'],
      attendancePercentage: (json['attendance_percentage'] as num).toDouble(),
      leaveHistory: json['leave_history'] as List<dynamic>,
    );
  }
}