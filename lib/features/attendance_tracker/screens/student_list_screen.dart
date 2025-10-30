import 'dart:math';
import 'package:ccet_hostel_warden_app/data/models/room_model.dart';
import 'package:ccet_hostel_warden_app/data/models/student_model.dart';
import 'package:ccet_hostel_warden_app/features/student_profile/screens/student_profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Helper class for managing complex attendance state
class AttendanceInfo {
  AttendanceStatus status;
  final bool hasApprovedLeave;
  final String? absenceReason;

  AttendanceInfo({
    this.status = AttendanceStatus.none,
    this.hasApprovedLeave = false,
    this.absenceReason,
  });
}

// Helper class for Room Assets
class RoomAsset {
  String name;
  IconData icon;
  int count;
  RoomAsset({required this.name, required this.icon, required this.count});
}

class StudentListScreen extends StatefulWidget {
  final RoomModel room;
  const StudentListScreen({super.key, required this.room});

  @override
  _StudentListScreenState createState() => _StudentListScreenState();
}

class _StudentListScreenState extends State<StudentListScreen> {
  bool _isLoading = true;
  List<StudentModel> _students = [];
  late List<RoomAsset> _roomAssets;
  late Map<String, AttendanceInfo> _attendanceState;

  @override
  void initState() {
    super.initState();
    _attendanceState = {};
    _roomAssets = [
      RoomAsset(name: 'Table', icon: Icons.table_bar_rounded, count: 3),
      RoomAsset(name: 'Steel Chair', icon: Icons.chair_alt_rounded, count: 3),
      RoomAsset(name: 'Cot', icon: Icons.king_bed_outlined, count: 3),
      RoomAsset(name: 'Cupboard', icon: Icons.kitchen_rounded, count: 3),
    ];
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    await Future.delayed(const Duration(milliseconds: 800));
    final random = Random(widget.room.id.hashCode);

    const firstNames = ['Aarav', 'Vivaan', 'Aditya', 'Vihaan', 'Arjun', 'Sai'];
    const lastNames = ['Sharma', 'Verma', 'Gupta', 'Singh', 'Kumar', 'Patel'];

    final fetchedStudents = List.generate(3, (index) {
      final firstName = firstNames[random.nextInt(firstNames.length)];
      final lastName = lastNames[random.nextInt(lastNames.length)];
      final studentId = (widget.room.id.hashCode + index).toString();
      final rollNo = '21CS${random.nextInt(900) + 100}';
      return StudentModel(id: studentId, name: '$firstName $lastName', rollNo: rollNo);
    });

    for (var student in fetchedStudents) {
      bool hasLeave = student.name.contains('Vivaan');
      String? reason;
      if (student.name.contains('Aditya')) {
        reason = "Feeling unwell, submitted medical certificate.";
      }
      _attendanceState[student.id] = AttendanceInfo(
        status: AttendanceStatus.none,
        hasApprovedLeave: hasLeave,
        absenceReason: reason,
      );
    }

    setState(() {
      _students = fetchedStudents;
      _isLoading = false;
    });
  }

  void _onStudentTap(StudentModel student) {
    Navigator.of(context).push(MaterialPageRoute(builder: (context) => StudentProfileScreen(studentId: student.id)));
  }

  void _updateStudentAttendance(StudentModel student, AttendanceStatus newStatus) {
    setState(() {
      final state = _attendanceState[student.id] ?? AttendanceInfo();
      state.status = newStatus;
      _attendanceState[student.id] = state;
    });
  }

  Future<void> _viewAbsenceReasonDialog(StudentModel student) async {
    final reason = _attendanceState[student.id]?.absenceReason;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Absence Reason: ${student.name}'),
        content: Text(
          reason ?? 'No reason was provided by the student.',
          style: const TextStyle(fontSize: 16),
        ),
        actions: [
          TextButton(
            child: const Text('OK'),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  Future<void> _saveRoomDetails() async {
    showDialog(context: context, barrierDismissible: false, builder: (context) => const Center(child: CircularProgressIndicator()));
    await Future.delayed(const Duration(seconds: 2));
    Navigator.of(context).pop();
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Details for Room ${widget.room.name} saved.'), backgroundColor: Colors.green));
  }

  Future<void> _showEditAssetDialog(RoomAsset asset) async {
    final countController = TextEditingController(text: asset.count.toString());
    final formKey = GlobalKey<FormState>();

    final newCount = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit ${asset.name}'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: countController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(labelText: 'Number of Units'),
            validator: (value) {
              if (value == null || value.isEmpty) return 'Cannot be empty.';
              final count = int.parse(value);
              if (count > 3) return 'Units cannot be more than 3.';
              return null;
            },
          ),
        ),
        actions: [
          TextButton(child: const Text('Cancel'), onPressed: () => Navigator.of(context).pop()),
          ElevatedButton(
            child: const Text('Save'),
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.of(context).pop(int.tryParse(countController.text));
              }
            },
          ),
        ],
      ),
    );
    if (newCount != null) {
      setState(() {
        asset.count = newCount;
      });
    }
  }

  Future<void> _showDeleteAssetDialog(RoomAsset asset) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete ${asset.name}?'),
        content: const Text('Are you sure you want to remove this asset?'),
        actions: [
          TextButton(child: const Text('Cancel'), onPressed: () => Navigator.of(context).pop(false)),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
    if (confirm == true) {
      setState(() {
        _roomAssets.remove(asset);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Room ${widget.room.name} - Inspection'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
        padding: const EdgeInsets.all(8.0),
        children: [
          _buildRoomAssetsCard(),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Text(
              "STUDENTS & ATTENDANCE",
              style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold, color: Colors.grey.shade600),
            ),
          ),
          const SizedBox(height: 8),
          ..._students.map((student) {
            final attendanceInfo = _attendanceState[student.id] ?? AttendanceInfo();
            return _buildStudentCard(student, attendanceInfo);
          }).toList(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _saveRoomDetails,
        icon: const Icon(Icons.save_alt_outlined),
        label: const Text("SAVE CHANGES"),
      ),
    );
  }

  Widget _buildRoomAssetsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Room Assets", style: Theme.of(context).textTheme.titleLarge),
            const Divider(height: 24),
            ..._roomAssets.map((asset) => _buildAssetRow(asset)).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildAssetRow(RoomAsset asset) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(asset.icon, size: 22, color: Theme.of(context).primaryColor),
          const SizedBox(width: 16),
          Expanded(child: Text(asset.name, style: const TextStyle(fontSize: 16))),
          Text("x ${asset.count}", style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(width: 8),
          IconButton(icon: const Icon(Icons.edit_outlined), onPressed: () => _showEditAssetDialog(asset), iconSize: 22, tooltip: 'Edit Count'),
          IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => _showDeleteAssetDialog(asset), iconSize: 22, color: Colors.red.shade400, tooltip: 'Delete Asset'),
        ],
      ),
    );
  }

  Widget _buildStudentCard(StudentModel student, AttendanceInfo attendanceInfo) {
    Color cardColor;
    switch (attendanceInfo.status) {
      case AttendanceStatus.present: cardColor = Colors.green.withOpacity(0.05); break;
      case AttendanceStatus.absent: cardColor = Colors.red.withOpacity(0.05); break;
      case AttendanceStatus.leave: cardColor = Colors.blue.withOpacity(0.05); break;
      default: cardColor = Theme.of(context).cardTheme.color ?? Colors.white;
    }

    return Card(
      color: cardColor,
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).primaryColor,
          child: Text(student.name.substring(0, 1), style: const TextStyle(color: Colors.white)),
        ),
        title: Text(student.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(student.rollNo),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildAttendanceButton(student, AttendanceStatus.present, "P", Colors.green),
            _buildAttendanceButton(student, AttendanceStatus.absent, "A", Colors.red),
            _buildAttendanceButton(student, AttendanceStatus.leave, "L", Colors.blue, isEnabled: attendanceInfo.hasApprovedLeave),
          ],
        ),
        onTap: () => _onStudentTap(student),
      ),
    );
  }

  Widget _buildAttendanceButton(StudentModel student, AttendanceStatus status, String label, Color color, {bool isEnabled = true}) {
    final attendanceInfo = _attendanceState[student.id] ?? AttendanceInfo();
    bool isSelected = attendanceInfo.status == status;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2.0),
      child: ElevatedButton(
        onPressed: isEnabled ? () {
          // Update the UI status first
          _updateStudentAttendance(student, status);
          // If marking absent, show the reason dialog
          if (status == AttendanceStatus.absent) {
            _viewAbsenceReasonDialog(student);
          }
        } : null,
        style: ElevatedButton.styleFrom(
          shape: const CircleBorder(),
          padding: const EdgeInsets.all(12),
          backgroundColor: isSelected ? color : Colors.grey.shade200,
          foregroundColor: isSelected ? Colors.white : Colors.black54,
          disabledBackgroundColor: Colors.grey.shade300,
          elevation: isSelected ? 2 : 0,
        ),
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }
}