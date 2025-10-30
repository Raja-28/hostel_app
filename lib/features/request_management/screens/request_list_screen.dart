import 'package:ccet_hostel_warden_app/data/models/base_request_model.dart';
import 'package:ccet_hostel_warden_app/data/models/leave_request_model.dart';
import 'package:ccet_hostel_warden_app/data/models/outing_request_model.dart';
import 'package:ccet_hostel_warden_app/features/request_management/screens/request_details_screen.dart';
import 'package:flutter/material.dart';

class RequestListScreen extends StatefulWidget {
  const RequestListScreen({super.key});

  @override
  State<RequestListScreen> createState() => _RequestListScreenState();
}

class _RequestListScreenState extends State<RequestListScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late Future<List<LeaveRequestModel>> _leaveRequestsFuture;
  late Future<List<OutingRequestModel>> _outingRequestsFuture;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadRequests();
  }

  void _loadRequests() {
    setState(() {
      _leaveRequestsFuture = _fetchLeaveRequests();
      _outingRequestsFuture = _fetchOutingRequests();
    });
  }

  // --- MODIFIED: This function is now hardcoded ---
  Future<List<LeaveRequestModel>> _fetchLeaveRequests() async {
    // Simulate a 1-second network delay
    await Future.delayed(const Duration(seconds: 1));
    // Return a hardcoded list of dummy data
    return [
      LeaveRequestModel(id: 'L001', studentName: 'Arun Kumar', rollNo: '21CS001', fromDate: '2025-09-26', toDate: '2025-09-28', reason: 'Family function', status: 'pending'),
      LeaveRequestModel(id: 'L002', studentName: 'Bhavya Sri', rollNo: '21EC005', fromDate: '2025-09-27', toDate: '2025-09-27', reason: 'Medical check-up', status: 'pending'),
    ];
  }

  // --- MODIFIED: This function is now hardcoded ---
  Future<List<OutingRequestModel>> _fetchOutingRequests() async {
    // Simulate a 1.5-second network delay
    await Future.delayed(const Duration(milliseconds: 1500));
    // Return a hardcoded list of dummy data
    return [
      OutingRequestModel(id: 'O001', studentName: 'Charles David', rollNo: '21ME010', outDate: '2025-09-25', outTime: '04:00 PM', reason: 'Shopping', status: 'pending'),
    ];
  }

  void _navigateToDetails(BaseRequestModel request) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => RequestDetailsScreen(request: request),
      ),
    );

    if (result == true) {
      // For the hardcoded version, just show a snackbar instead of reloading
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('List would refresh with a live API.'), backgroundColor: Colors.blueAccent),
      );
    }
  }

  Future<void> _handleRefresh() async {
    _loadRequests();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TabBar(
          controller: _tabController,
          labelColor: Theme.of(context).primaryColor,
          unselectedLabelColor: Colors.grey,
          indicatorColor: Theme.of(context).primaryColor,
          tabs: const [
            Tab(text: 'Leave Requests'),
            Tab(text: 'Outing Requests'),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [_buildLeaveRequestList(), _buildOutingRequestList()],
          ),
        ),
      ],
    );
  }

  Widget _buildLeaveRequestList() {
    return FutureBuilder<List<LeaveRequestModel>>(
      future: _leaveRequestsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('${snapshot.error}'));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No pending leave requests.'));
        }
        final requests = snapshot.data!;
        return RefreshIndicator(
          onRefresh: _handleRefresh,
          child: ListView.builder(
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final request = requests[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: ListTile(
                  title: Text(request.studentName),
                  subtitle: Text('Dates: ${request.fromDate} to ${request.toDate}'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _navigateToDetails(request),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildOutingRequestList() {
    return FutureBuilder<List<OutingRequestModel>>(
      future: _outingRequestsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('${snapshot.error}'));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No pending outing requests.'));
        }
        final requests = snapshot.data!;
        return RefreshIndicator(
          onRefresh: _handleRefresh,
          child: ListView.builder(
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final request = requests[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: ListTile(
                  title: Text(request.studentName),
                  subtitle: Text('Date: ${request.outDate} at ${request.outTime}'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _navigateToDetails(request),
                ),
              );
            },
          ),
        );
      },
    );
  }
}