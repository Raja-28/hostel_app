import 'dart:async';
import 'package:ccet_hostel_warden_app/data/models/student_model.dart';
import 'package:ccet_hostel_warden_app/features/student_profile/screens/student_profile_screen.dart';
import 'package:flutter/material.dart';

class StudentSearchScreen extends StatefulWidget {
  const StudentSearchScreen({super.key});

  @override
  State<StudentSearchScreen> createState() => _StudentSearchScreenState();
}

class _StudentSearchScreenState extends State<StudentSearchScreen> {
  final _searchController = TextEditingController();
  Future<List<StudentModel>>? _searchResultsFuture;
  Timer? _debounce;

  // --- NEW: Hardcoded list of students ---
  final List<StudentModel> _allStudents = [
    StudentModel(id: '1', name: 'Arun Kumar', rollNo: '21CS001'),
    StudentModel(id: '2', name: 'Bhavya Sri', rollNo: '21EC005'),
    StudentModel(id: '3', name: 'Charles David', rollNo: '21ME010'),
    StudentModel(id: '4', name: 'Divya Sharma', rollNo: '21CS015'),
    StudentModel(id: '5', name: 'Arjun Reddy', rollNo: '21CE020'),
  ];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (_searchController.text.isNotEmpty) {
        setState(() {
          _searchResultsFuture = _fetchSearchResults(_searchController.text);
        });
      } else {
        setState(() {
          _searchResultsFuture = null;
        });
      }
    });
  }

  // --- MODIFIED: This function is now hardcoded ---
  Future<List<StudentModel>> _fetchSearchResults(String query) async {
    // Simulate a short network delay
    await Future.delayed(const Duration(milliseconds: 400));

    final lowerCaseQuery = query.toLowerCase();

    // Filter the hardcoded list
    final results = _allStudents.where((student) {
      final nameMatches = student.name.toLowerCase().contains(lowerCaseQuery);
      final rollNoMatches = student.rollNo.toLowerCase().contains(lowerCaseQuery);
      return nameMatches || rollNoMatches;
    }).toList();

    return results;
  }

  void _onStudentTap(StudentModel student) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => StudentProfileScreen(studentId: student.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            autofocus: true,
            decoration: InputDecoration(
              hintText: 'Search by name or roll number...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.0),
              ),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _searchController.clear();
                },
              )
                  : null,
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: _buildSearchResults(),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResults() {
    if (_searchResultsFuture == null) {
      return const Center(child: Text('Start typing to search for a student.'));
    }

    return FutureBuilder<List<StudentModel>>(
      future: _searchResultsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('${snapshot.error}'));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No students found.'));
        }

        final students = snapshot.data!;
        return ListView.builder(
          itemCount: students.length,
          itemBuilder: (context, index) {
            final student = students[index];
            return Card(
              child: ListTile(
                title: Text(student.name),
                subtitle: Text(student.rollNo),
                onTap: () => _onStudentTap(student),
              ),
            );
          },
        );
      },
    );
  }
}