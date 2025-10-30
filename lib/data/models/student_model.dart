enum AttendanceStatus { present, absent, leave, none }

class StudentModel {
  final String id;
  final String name;
  final String rollNo;
  AttendanceStatus status;

  StudentModel({
    required this.id,
    required this.name,
    required this.rollNo,
    this.status = AttendanceStatus.none,
  });

  factory StudentModel.fromJson(Map<String, dynamic> json) {
    return StudentModel(
      id: json['student_id'].toString(),
      name: json['student_name'],
      rollNo: json['roll_no'],
    );
  }
}