import 'base_request_model.dart';

class OutingRequestModel extends BaseRequestModel {
  final String outDate;
  final String outTime;

  OutingRequestModel({
    required super.id,
    required super.studentName,
    required super.rollNo,
    required this.outDate,
    required this.outTime,
    required super.reason,
    required super.status,
  });
}