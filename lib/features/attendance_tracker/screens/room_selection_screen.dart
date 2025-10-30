import 'dart:math';
import 'package:ccet_hostel_warden_app/data/models/floor_model.dart';
import 'package:ccet_hostel_warden_app/data/models/room_model.dart';
import 'package:ccet_hostel_warden_app/features/attendance_tracker/screens/student_list_screen.dart';
import 'package:flutter/material.dart';

// Helper class to hold room status data
class RoomStatusInfo {
  final RoomModel room;
  final int totalStudents;
  final int studentsPresent;

  RoomStatusInfo({
    required this.room,
    required this.totalStudents,
    required this.studentsPresent,
  });
}

class RoomSelectionScreen extends StatefulWidget {
  final FloorModel floor;
  const RoomSelectionScreen({super.key, required this.floor});

  @override
  State<RoomSelectionScreen> createState() => _RoomSelectionScreenState();
}

class _RoomSelectionScreenState extends State<RoomSelectionScreen> {
  late Future<List<RoomStatusInfo>> _roomStatusFuture;

  @override
  void initState() {
    super.initState();
    _roomStatusFuture = _fetchRoomStatus(widget.floor.id);
  }

  Future<List<RoomStatusInfo>> _fetchRoomStatus(String floorId) async {
    await Future.delayed(const Duration(milliseconds: 700));
    List<RoomModel> generateRooms(String floorPrefix) {
      return List.generate(16, (index) {
        final roomNumber = (index + 1).toString().padLeft(2, '0');
        final roomName = '$floorPrefix$roomNumber';
        final roomId = '${floorId}_$roomNumber';
        return RoomModel(id: roomId, name: roomName);
      });
    }
    final rooms = {
      '1': generateRooms('G'),
      '2': generateRooms('F'),
      '3': generateRooms('S'),
      '4': generateRooms('T'),
    }[floorId] ?? [];
    final random = Random();
    return rooms.map((room) {
      final totalStudents = 3;
      final studentsPresent = random.nextInt(totalStudents + 1);
      return RoomStatusInfo(
        room: room,
        totalStudents: totalStudents,
        studentsPresent: studentsPresent,
      );
    }).toList();
  }

  void _onRoomTap(RoomModel room) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => StudentListScreen(room: room)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      appBar: AppBar(
        title: Text('${widget.floor.name} - Floor Plan'),
        backgroundColor: Colors.white,
        elevation: 1,
      ),
      body: FutureBuilder<List<RoomStatusInfo>>(
        future: _roomStatusFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No room data available.'));
          }

          final roomStatuses = snapshot.data!;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // --- TOP: ENTRANCE GATE ---
                _buildGate("ENTRANCE GATE", Icons.sensor_door_outlined),

                // --- FIRST BLOCK OF ROOMS AND CORRIDOR ---
                _buildCorridorSection(
                  leftRooms: roomStatuses.sublist(0, 4),
                  rightRooms: roomStatuses.sublist(4, 8),
                ),

                // --- MIDDLE: STAIRS ---
                _buildStairs(),

                // --- SECOND BLOCK OF ROOMS AND CORRIDOR ---
                _buildCorridorSection(
                  leftRooms: roomStatuses.sublist(8, 12),
                  rightRooms: roomStatuses.sublist(12, 16),
                ),

                // --- BOTTOM: EXIT GATE ---
                _buildGate("EXIT GATE", Icons.exit_to_app_outlined),
              ],
            ),
          );
        },
      ),
    );
  }

  // --- WIDGETS FOR THE ARCHITECTURAL LAYOUT ---

  Widget _buildGate(String label, IconData icon) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.grey.shade600),
          const SizedBox(width: 12),
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade700,
              letterSpacing: 2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStairs() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blueGrey.shade50,
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.stairs_outlined, color: Colors.blueGrey),
          SizedBox(width: 12),
          Text(
            'STAIRS',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.blueGrey,
              letterSpacing: 2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCorridorSection({required List<RoomStatusInfo> leftRooms, required List<RoomStatusInfo> rightRooms}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left column of rooms
        Expanded(
          flex: 3,
          child: Column(children: leftRooms.map((status) => _buildRoomCard(status)).toList()),
        ),
        // Spacer for the corridor
        const Spacer(flex: 2),
        // Right column of rooms
        Expanded(
          flex: 3,
          child: Column(children: rightRooms.map((status) => _buildRoomCard(status)).toList()),
        ),
      ],
    );
  }

  Widget _buildRoomCard(RoomStatusInfo statusInfo) {
    final Color statusColor;
    if (statusInfo.studentsPresent == statusInfo.totalStudents) {
      statusColor = Colors.green; // Full
    } else if (statusInfo.studentsPresent > 0) {
      statusColor = Colors.orange; // Partially occupied
    } else {
      statusColor = Colors.red; // Empty
    }

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(
        side: BorderSide(color: statusColor.withOpacity(0.5), width: 1.5),
        borderRadius: BorderRadius.circular(10),
      ),
      child: InkWell(
        onTap: () => _onRoomTap(statusInfo.room),
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 16.0),
          child: Row(
            children: [
              // Status color indicator
              Container(
                width: 8,
                height: 30,
                decoration: BoxDecoration(
                  color: statusColor,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 12),
              // Room name
              Text(
                statusInfo.room.name,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const Spacer(),
              // Occupancy text
              Text(
                '${statusInfo.studentsPresent}/${statusInfo.totalStudents}',
                style: TextStyle(color: Colors.grey.shade700, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}