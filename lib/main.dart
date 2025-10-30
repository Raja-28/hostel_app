import 'package:ccet_hostel_warden_app/features/dashboard/screens/dashboard_screen.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ccet_hostel_warden_app/features/auth/screens/login_screen.dart';
import 'package:ccet_hostel_warden_app/themes/themes.dart';
// ... keep your SynergyTheme class here ...

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Check if the user is already logged in
  final prefs = await SharedPreferences.getInstance();
  final bool isLoggedIn = prefs.getString('username') != null;

  runApp(MyApp(isLoggedIn: isLoggedIn));
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;
  const MyApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CCET Hostel Warden',
      debugShowCheckedModeBanner: false,
      theme: SynergyTheme.synergyLightTheme,

      // Set the home screen based on the login status
      home: isLoggedIn ? const DashboardScreen() : const LoginScreen(),
    );
  }
}