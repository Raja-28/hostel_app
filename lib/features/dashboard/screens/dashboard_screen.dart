import 'package:ccet_hostel_warden_app/features/auth/screens/login_screen.dart';
import 'package:ccet_hostel_warden_app/features/attendance_tracker/screens/floor_selection_screen.dart';
import 'package:ccet_hostel_warden_app/features/reports/screens/report_generation_screen.dart';
import 'package:ccet_hostel_warden_app/features/request_management/screens/request_list_screen.dart';
import 'package:ccet_hostel_warden_app/features/search/screens/student_search_screen.dart';
import 'package:ccet_hostel_warden_app/features/student_profile/screens/all_students_screen.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;
  final PageController _pageController = PageController();

  late final List<Widget> _pages;

  static const List<String> _pageTitles = <String>[
    'Hostel Logs', 'Attendance', 'Requests', 'Search', 'Students', 'Reports',
  ];

  static const List<IconData> _navIcons = [
    Icons.dashboard_rounded, Icons.checklist_rtl_rounded, Icons.mail_rounded, Icons.search_rounded, Icons.groups_rounded, Icons.assessment_rounded,
  ];

  @override
  void initState() {
    super.initState();
    // The Home Dashboard UI is now the first page in our list
    _pages = <Widget>[
      _buildHomePage(), // The proficient home screen UI is now here
      const FloorSelectionScreen(),
      const RequestListScreen(),
      const StudentSearchScreen(),
      const AllStudentsScreen(),
      const ReportGenerationScreen(),
    ];
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _navigateToPage(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginScreen()), (Route<dynamic> route) => false,
      );
    }
  }

  void _showLogoutConfirmationDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Confirm Logout'),
          content: const Text('Are you sure you want to log out?'),
          actions: <Widget>[
            TextButton(child: const Text('Cancel'), onPressed: () => Navigator.of(context).pop()),
            ElevatedButton(
              child: const Text('Logout'),
              onPressed: () {
                Navigator.of(context).pop();
                _logout();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      body: SafeArea(
        child: Column(
          children: [
            _buildCustomHeader(),
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) { setState(() { _selectedIndex = index; }); },
                children: _pages,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildCustomBottomNav(),
    );
  }

  // --- WIDGETS FOR THE DASHBOARD SHELL ---

  Widget _buildCustomHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: Theme.of(context).primaryColor,
            child: const Icon(Icons.security_outlined, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Text(
                _pageTitles[_selectedIndex],
                key: ValueKey<int>(_selectedIndex),
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          InkWell(
            onTap: _showLogoutConfirmationDialog,
            borderRadius: BorderRadius.circular(30),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.2), spreadRadius: 1, blurRadius: 5)],
              ),
              child: const Icon(Icons.logout_rounded),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomBottomNav() {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10)],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(_navIcons.length, (index) {
          return _buildNavItem(_navIcons[index], _pageTitles[index], index);
        }),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    final bool isSelected = _selectedIndex == index;
    return InkWell(
      onTap: () => _navigateToPage(index),
      borderRadius: BorderRadius.circular(30),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? Theme.of(context).primaryColor : Colors.transparent,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: isSelected ? Colors.white : Colors.grey.shade600, size: 26),
      ),
    );
  }

  // --- WIDGETS FOR THE INTEGRATED HOME PAGE ---

  Widget _buildHomePage() {
    final String formattedDate = DateFormat('EEEE, MMMM d').format(DateTime.now());
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(formattedDate.toUpperCase(), style: TextStyle(color: Colors.grey.shade600, letterSpacing: 1)),
          const SizedBox(height: 4),
          const Text("Today's Summary", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          _buildAlertCard(),
          const SizedBox(height: 24),
          _buildSectionHeader("Pending Approvals", () => _navigateToPage(2)),
          _buildPendingApprovals(),
          const SizedBox(height: 24),
          _buildSectionHeader("Daily Attendance", () => _navigateToPage(1)),
          _buildAttendanceSummary(),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, VoidCallback? onViewAll) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        if (onViewAll != null) TextButton(onPressed: onViewAll, child: const Text("View All")),
      ],
    );
  }

  Widget _buildAlertCard() {
    return Card(
      color: Colors.red.shade50,
      elevation: 0,
      shape: RoundedRectangleBorder(side: BorderSide(color: Colors.red.shade200), borderRadius: BorderRadius.circular(12)),
      child: const Padding(
        padding: EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red, size: 32),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Action Required", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.red)),
                  SizedBox(height: 4),
                  Text("2 students have not returned from outing.", style: TextStyle(color: Colors.black87)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPendingApprovals() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          ListTile(
            leading: const CircleAvatar(child: Text("AK")),
            title: const Text("Arun Kumar"),
            subtitle: const Text("Leave Request: Family Function"),
            trailing: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey.shade400),
            onTap: () => _navigateToPage(2),
          ),
          const Divider(height: 1, indent: 16, endIndent: 16),
          ListTile(
            leading: const CircleAvatar(child: Text("CD")),
            title: const Text("Charles David"),
            subtitle: const Text("Outing Request: Shopping"),
            trailing: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey.shade400),
            onTap: () => _navigateToPage(2),
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceSummary() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildFloorProgress("Ground Floor", 0.95, "45/48"),
            const SizedBox(height: 16),
            _buildFloorProgress("First Floor", 1.0, "48/48"),
            const SizedBox(height: 16),
            _buildFloorProgress("Second Floor", 0.87, "42/48"),
            const SizedBox(height: 16),
            _buildFloorProgress("Third Floor", 0.91, "44/48"),
          ],
        ),
      ),
    );
  }

  Widget _buildFloorProgress(String floorName, double percentage, String ratio) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(floorName, style: const TextStyle(fontWeight: FontWeight.w600)),
            Text(ratio, style: const TextStyle(color: Colors.grey)),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: percentage,
          minHeight: 8,
          borderRadius: BorderRadius.circular(4),
          backgroundColor: Colors.grey.shade200,
          color: percentage > 0.9 ? Colors.green : (percentage > 0.8 ? Colors.orange : Colors.red),
        ),
      ],
    );
  }
}