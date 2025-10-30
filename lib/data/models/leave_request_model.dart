import 'base_request_model.dart';

class LeaveRequestModel extends BaseRequestModel {
  final String fromDate;
  final String toDate;

  LeaveRequestModel({
    required super.id,
    required super.studentName,
    required super.rollNo,
    required this.fromDate,
    required this.toDate,
    required super.reason,
    required super.status,
  });
}