import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ReportGenerationScreen extends StatefulWidget {
  const ReportGenerationScreen({super.key});

  @override
  State<ReportGenerationScreen> createState() => _ReportGenerationScreenState();
}

class _ReportGenerationScreenState extends State<ReportGenerationScreen> {
  String? _selectedReportType = 'daily_attendance';
  DateTimeRange _selectedDateRange = DateTimeRange(
    start: DateTime.now().subtract(const Duration(days: 7)),
    end: DateTime.now(),
  );
  bool _isLoading = false;

  Future<void> _selectDateRange(BuildContext context) async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      initialDateRange: _selectedDateRange,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDateRange) {
      setState(() {
        _selectedDateRange = picked;
      });
    }
  }

  // --- MODIFIED: This function now simulates an Excel report ---
  Future<void> _generateReport() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 2)); // Simulate generation
    setState(() => _isLoading = false);

    if (mounted) {
      // Show a dialog confirming the Excel report is ready
      final reportName = '${_selectedReportType}_${DateFormat('yyyy-MM-dd').format(_selectedDateRange.start)}.xlsx';
      _showReportReadyDialog(reportName);
    }
  }

  // --- NEW: Confirmation Dialog for Excel Download ---
  void _showReportReadyDialog(String reportName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green),
            SizedBox(width: 10),
            Text('Report Ready'),
          ],
        ),
        content: Text('Your Excel report "$reportName" has been generated and is ready for download.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
          ElevatedButton.icon(
            icon: const Icon(Icons.download_for_offline_outlined),
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Simulating Excel file download...'),
                  backgroundColor: Colors.blue,
                ),
              );
            },
            label: const Text('Download Excel'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildSectionTitle("1. Select Report Type"),
            _buildReportTypeCard(),
            const SizedBox(height: 24),
            _buildSectionTitle("2. Select Date Range"),
            _buildDateRangeCard(),
            const Spacer(),
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton.icon(
              onPressed: _generateReport,
              icon: const Icon(Icons.downloading_rounded),
              label: const Text('GENERATE & EXPORT'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.grey.shade600,
        ),
      ),
    );
  }

  Widget _buildReportTypeCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: DropdownButtonFormField<String>(
          value: _selectedReportType,
          decoration: const InputDecoration(
            border: InputBorder.none,
            prefixIcon: Icon(Icons.description_outlined),
          ),
          items: const [
            DropdownMenuItem(value: 'daily_attendance', child: Text('Daily Attendance Report')),
            DropdownMenuItem(value: 'leave_report', child: Text('Leave Report')),
            DropdownMenuItem(value: 'asset_summary', child: Text('Room Asset Summary')),
          ],
          onChanged: (value) {
            setState(() {
              _selectedReportType = value;
            });
          },
        ),
      ),
    );
  }

  Widget _buildDateRangeCard() {
    final formattedStartDate = DateFormat('dd MMM, yyyy').format(_selectedDateRange.start);
    final formattedEndDate = DateFormat('dd MMM, yyyy').format(_selectedDateRange.end);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _selectDateRange(context),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              const Icon(Icons.date_range_outlined, color: Colors.grey),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('From', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                    Text(formattedStartDate, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('To', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                    Text(formattedEndDate, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              const Icon(Icons.edit_calendar_outlined),
            ],
          ),
        ),
      ),
    );
  }
}