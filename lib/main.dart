import 'package:flutter/material.dart';
import 'screens/pin_login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/farmer_registration_screen.dart';
import 'screens/farmer_list_screen.dart';
import 'screens/farmer_stats_screen.dart';
import 'screens/language_selection_screen.dart';

void main() {
  runApp(const KrishiConnectApp());
}

class KrishiConnectApp extends StatelessWidget {
  const KrishiConnectApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KrishiConnect',
      theme: ThemeData(
        primarySwatch: Colors.green,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      debugShowCheckedModeBanner: false,
      home: const PinLoginScreen(), // Start from PIN screen
      routes: {
        '/dashboard': (context) => const DashboardScreen(),
        '/register': (context) => const FarmerRegistrationScreen(),
        '/farmerList': (context) => const FarmerListScreen(),
        '/farmerStats': (context) => const FarmerStatsScreen(),
        '/languageSelection': (context) =>  LanguageSelectionScreen(),
      },
    );
  }
}
