import 'package:ccet_hostel_warden_app/data/models/base_request_model.dart';
import 'package:ccet_hostel_warden_app/data/models/leave_request_model.dart';
import 'package:ccet_hostel_warden_app/data/models/outing_request_model.dart';
import 'package:flutter/material.dart';
// Note: 'http' and 'dart:convert' are no longer needed.

class RequestDetailsScreen extends StatefulWidget {
  final BaseRequestModel request;

  const RequestDetailsScreen({super.key, required this.request});

  @override
  State<RequestDetailsScreen> createState() => _RequestDetailsScreenState();
}

class _RequestDetailsScreenState extends State<RequestDetailsScreen> {
  bool _isLoading = false;

  // --- MODIFIED: This function is now hardcoded ---
  Future<void> _updateRequestStatus(String newStatus) async {
    setState(() {
      _isLoading = true;
    });

    // Simulate a 1-second network delay
    await Future.delayed(const Duration(seconds: 1));

    // --- Bypassed API Call ---
    // The real http.post() call is removed.

    // Always assume success and navigate back to the list screen
    if (mounted) {
      // Show a success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Request has been ${newStatus}.'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.of(context).pop(true); // Pop with 'true' to signal a refresh
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLeave = widget.request is LeaveRequestModel;

    return Scaffold(
      appBar: AppBar(
        title: Text(isLeave ? 'Leave Request Details' : 'Outing Request Details'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Student:', widget.request.studentName),
            _buildDetailRow('Roll No:', widget.request.rollNo),
            if (isLeave) ...[
              _buildDetailRow('From:', (widget.request as LeaveRequestModel).fromDate),
              _buildDetailRow('To:', (widget.request as LeaveRequestModel).toDate),
            ] else ...[
              _buildDetailRow('Date:', (widget.request as OutingRequestModel).outDate),
              _buildDetailRow('Time:', (widget.request as OutingRequestModel).outTime),
            ],
            _buildDetailRow('Reason:', widget.request.reason),
            _buildDetailRow('Status:', widget.request.status, isStatus: true),
            const Spacer(),
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _updateRequestStatus('rejected'),
                    icon: const Icon(Icons.close),
                    label: const Text('REJECT'),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _updateRequestStatus('approved'),
                    icon: const Icon(Icons.check),
                    label: const Text('APPROVE'),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isStatus = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 16,
                color: isStatus ? (value == 'pending' ? Colors.orange : Colors.black) : Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}