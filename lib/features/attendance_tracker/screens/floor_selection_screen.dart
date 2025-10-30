import 'package:ccet_hostel_warden_app/data/models/floor_model.dart';
import 'package:ccet_hostel_warden_app/features/attendance_tracker/screens/room_selection_screen.dart';
import 'package:flutter/material.dart';

class FloorSelectionScreen extends StatefulWidget {
  const FloorSelectionScreen({super.key});

  @override
  State<FloorSelectionScreen> createState() => _FloorSelectionScreenState();
}

class _FloorSelectionScreenState extends State<FloorSelectionScreen> {
  late Future<List<FloorModel>> _floorsFuture;

  @override
  void initState() {
    super.initState();
    _floorsFuture = _fetchFloors();
  }

  // --- MODIFIED: This function is now hardcoded ---
  Future<List<FloorModel>> _fetchFloors() async {
    // Simulate a 1-second network delay
    await Future.delayed(const Duration(seconds: 1));

    // Return a hardcoded list of dummy data
    return [
      FloorModel(id: '1', name: 'Ground Floor'),
      FloorModel(id: '2', name: 'First Floor'),
      FloorModel(id: '3', name: 'Second Floor'),
      FloorModel(id: '4', name: 'Third Floor'),
    ];
  }

  void _onFloorTap(FloorModel floor) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => RoomSelectionScreen(floor: floor),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<FloorModel>>(
      future: _floorsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text('Error: ${snapshot.error}', textAlign: TextAlign.center),
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No floors found.'));
        }

        final floors = snapshot.data!;
        return ListView.builder(
          padding: const EdgeInsets.all(8.0),
          itemCount: floors.length,
          itemBuilder: (context, index) {
            final floor = floors[index];
            return Card(
              elevation: 2.0,
              margin: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 8.0),
              child: ListTile(
                leading: Icon(Icons.layers_outlined, color: Theme.of(context).primaryColor),
                title: Text(floor.name, style: const TextStyle(fontWeight: FontWeight.w500)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _onFloorTap(floor),
              ),
            );
          },
        );
      },
    );
  }
}