import 'package:ccet_hostel_warden_app/data/models/student_profile_model.dart';
import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:url_launcher/url_launcher.dart';

class StudentProfileScreen extends StatefulWidget {
  final String studentId;
  const StudentProfileScreen({super.key, required this.studentId});

  @override
  State<StudentProfileScreen> createState() => _StudentProfileScreenState();
}

class _StudentProfileScreenState extends State<StudentProfileScreen> {
  late Future<StudentProfileModel> _profileFuture;

  @override
  void initState() {
    super.initState();
    _profileFuture = _fetchStudentProfile(widget.studentId);
  }

  Future<StudentProfileModel> _fetchStudentProfile(String studentId) async {
    await Future.delayed(const Duration(milliseconds: 900));
    final dummyProfiles = {
      '1': StudentProfileModel(id: '1', name: 'Arun Kumar', rollNo: '21CS001', roomName: 'G01', guardianName: 'Ramesh Kumar', guardianPhone: '9876543210', attendancePercentage: 92.5, leaveHistory: ['2025-08-15', '2025-09-10']),
      '2': StudentProfileModel(id: '2', name: 'Bhavya Sri', rollNo: '21EC005', roomName: 'G01', guardianName: 'Suresh Rao', guardianPhone: '9123456789', attendancePercentage: 98.0, leaveHistory: []),
      '3': StudentProfileModel(id: '3', name: 'Charles David', rollNo: '21ME010', roomName: 'G02', guardianName: 'David Raj', guardianPhone: '9988776655', attendancePercentage: 85.2, leaveHistory: ['2025-07-22']),
    };
    final int idHash = studentId.hashCode;
    return dummyProfiles[studentId] ?? StudentProfileModel(id: studentId, name: 'Student ${idHash % 100}', rollNo: '21CS${idHash % 900 + 100}', roomName: 'F05', guardianName: 'Guardian Name', guardianPhone: '9876543210', attendancePercentage: (idHash % 30 + 70).toDouble(), leaveHistory: []);
  }

  // Helper to launch the phone dialer
  void _callGuardian(String phoneNumber) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not launch phone dialer.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      appBar: AppBar(
        title: const Text('Student Profile'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black87,
      ),
      body: FutureBuilder<StudentProfileModel>(
        future: _profileFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: Text('No profile data found.'));
          }

          final profile = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            children: [
              _buildProfileHeader(profile),
              const SizedBox(height: 24),
              _buildStatsRow(profile),
              const SizedBox(height: 24),
              _buildSectionTitle('Hostel & Academic Details'),
              _buildDetailCard(
                icon: Icons.school_outlined,
                children: [
                  _buildDetailRow('Roll Number', profile.rollNo),
                  _buildDetailRow('Room Number', profile.roomName),
                ],
              ),
              const SizedBox(height: 16),
              _buildSectionTitle('Guardian Contact'),
              _buildDetailCard(
                icon: Icons.shield_outlined,
                children: [
                  _buildDetailRow('Name', profile.guardianName),
                  _buildDetailRow(
                    'Phone',
                    profile.guardianPhone,
                    trailing: IconButton(
                      icon: Icon(Icons.phone_outlined, color: Theme.of(context).primaryColor),
                      onPressed: () => _callGuardian(profile.guardianPhone),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  // --- ENHANCED WIDGETS ---

  Widget _buildProfileHeader(StudentProfileModel profile) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: [Theme.of(context).primaryColor, const Color(0xFF1A6AB3).withOpacity(0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).primaryColor.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 35,
            backgroundColor: Colors.white,
            child: Text(
              profile.name.substring(0, 1),
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColor,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                profile.name,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 4),
              Text(
                profile.rollNo,
                style: TextStyle(fontSize: 16, color: Colors.white.withOpacity(0.8)),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildStatsRow(StudentProfileModel profile) {
    return Row(
      children: [
        Expanded(
          child: CircularPercentIndicator(
            radius: 55.0,
            lineWidth: 10.0,
            animation: true,
            percent: profile.attendancePercentage / 100,
            center: Text(
              "${profile.attendancePercentage.toStringAsFixed(1)}%",
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20.0),
            ),
            footer: const Padding(
              padding: EdgeInsets.only(top: 8.0),
              child: Text("Attendance", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black54)),
            ),
            circularStrokeCap: CircularStrokeCap.round,
            progressColor: Colors.green,
            backgroundColor: Colors.green.shade100,
          ),
        ),
        Expanded(
          child: Column(
            children: [
              Text(
                profile.leaveHistory.length.toString(),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 40.0),
              ),
              const Text("Total Leaves", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black54)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, top: 8.0),
      child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
    );
  }

  Widget _buildDetailCard({required List<Widget> children, IconData? icon}) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(children: children),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {Widget? trailing}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 15)),
          const Spacer(),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          if (trailing != null) ...[const SizedBox(width: 8), trailing],
        ],
      ),
    );
  }
}