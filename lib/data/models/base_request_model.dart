abstract class BaseRequestModel {
  final String id;
  final String studentName;
  final String rollNo;
  final String reason;
  final String status;

  BaseRequestModel({
    required this.id,
    required this.studentName,
    required this.rollNo,
    required this.reason,
    required this.status,
  });
}