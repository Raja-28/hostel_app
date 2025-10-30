import 'package:ccet_hostel_warden_app/data/models/student_profile_model.dart';
import 'package:flutter/material.dart';

class AllStudentsScreen extends StatefulWidget {
  const AllStudentsScreen({super.key});

  @override
  State<AllStudentsScreen> createState() => _AllStudentsScreenState();
}

class _AllStudentsScreenState extends State<AllStudentsScreen> {
  late Future<List<StudentProfileModel>> _profilesFuture;

  @override
  void initState() {
    super.initState();
    _profilesFuture = _fetchAllStudentProfiles();
  }

  // --- MODIFIED: This function now returns a LIST of profiles ---
  Future<List<StudentProfileModel>> _fetchAllStudentProfiles() async {
    // Simulate a network delay
    await Future.delayed(const Duration(milliseconds: 1200));

    // Return a hardcoded list of all student profiles
    return [
      StudentProfileModel(id: '1', name: 'Arun Kumar', rollNo: '21CS001', roomName: 'G01', guardianName: 'Ramesh Kumar', guardianPhone: '9876543210', attendancePercentage: 92.5, leaveHistory: ['2025-08-15', '2025-09-10']),
      StudentProfileModel(id: '2', name: 'Bhavya Sri', rollNo: '21EC005', roomName: 'G01', guardianName: 'Suresh Rao', guardianPhone: '9123456789', attendancePercentage: 98.0, leaveHistory: []),
      StudentProfileModel(id: '3', name: 'Charles David', rollNo: '21ME010', roomName: 'G02', guardianName: 'David Raj', guardianPhone: '9988776655', attendancePercentage: 85.2, leaveHistory: ['2025-07-22']),
      StudentProfileModel(id: '4', name: 'Divya Sharma', rollNo: '21CS015', roomName: 'F01', guardianName: 'Anil Sharma', guardianPhone: '9876501234', attendancePercentage: 95.1, leaveHistory: ['2025-09-01']),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
      ),
      body: FutureBuilder<List<StudentProfileModel>>(
        future: _profilesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No profile data found.'));
          }

          final profiles = snapshot.data!;
          // --- MODIFIED: Use a ListView.builder to show all profiles ---
          return ListView.builder(
            itemCount: profiles.length,
            itemBuilder: (context, index) {
              final profile = profiles[index];
              return Card(
                elevation: 3,
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildProfileHeader(profile),
                      const Divider(height: 24),
                      _buildDetailRow('Room Number:', profile.roomName),
                      _buildDetailRow('Guardian:', profile.guardianName),
                      _buildDetailRow('Guardian Phone:', profile.guardianPhone),
                      _buildDetailRow('Attendance:', '${profile.attendancePercentage.toStringAsFixed(1)}%'),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildProfileHeader(StudentProfileModel profile) {
    return Row(
      children: [
        CircleAvatar(
          radius: 25,
          backgroundColor: Theme.of(context).primaryColorLight,
          child: const Icon(Icons.person, size: 30, color: Colors.white),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(profile.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text(profile.rollNo, style: const TextStyle(fontSize: 14, color: Colors.grey)),
          ],
        )
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}