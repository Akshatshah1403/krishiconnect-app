import 'package:flutter/material.dart';
import '../services/database_helper.dart';
import '../services/location_service.dart';
import '../services/weather_service.dart';
import '../services/voice_service.dart';
import '../services/csv_exporter.dart';
import 'language_selection_screen.dart';
import 'farmer_registration_screen.dart';
import 'farmer_list_screen.dart';
import 'farmer_stats_screen.dart';
import 'package:geolocator/geolocator.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String? locationDisplay = "Loading location...";
  int totalFarmers = 0;
  int districtCount = 0;
  Map<String, int> farmingTypes = {};

  @override
  void initState() {
    super.initState();
    _fetchLocation();
    _fetchDashboardStats();
  }

  Future<void> _fetchLocation() async {
    final position = await LocationService.getCurrentLocation();
    if (position != null) {
      setState(() {
        locationDisplay =
            "Lat: ${position.latitude.toStringAsFixed(4)}, Long: ${position.longitude.toStringAsFixed(4)}";
      });

      final weather = await WeatherService.getWeather(position.latitude, position.longitude);
      if (weather != null) {
        setState(() {
          locationDisplay = "$locationDisplay\n🌤 ${weather['weather'][0]['main']}, "
              "${weather['main']['temp']}°C";
        });
      }
    } else {
      setState(() {
        locationDisplay = "Location unavailable.";
      });
    }
  }

  Future<void> _fetchDashboardStats() async {
    totalFarmers = await DatabaseHelper.instance.getFarmerCount();
    districtCount = await DatabaseHelper.instance.getDistrictCount();
    farmingTypes = await DatabaseHelper.instance.getFarmingTypeDistribution();
    setState(() {});
  }

  void _resetLanguage(BuildContext context) async {
    await DatabaseHelper.instance.clearLanguage();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) =>  LanguageSelectionScreen()),
    );
  }

  void _openFarmerRegistration(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const FarmerRegistrationScreen()),
    );
  }

  void _openFarmerList(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const FarmerListScreen()),
    );
  }

  void _openStatsScreen(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const FarmerStatsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('KrishiConnect'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _resetLanguage(context),
            tooltip: 'Change Language',
          )
        ],
      ),
      body: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFD9F5D4), Color(0xFFF0FFF0)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            children: [
              const Icon(Icons.agriculture, size: 80, color: Colors.green),
              const SizedBox(height: 10),
              const Text(
                'Welcome to KrishiConnect',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Text(locationDisplay ?? '', textAlign: TextAlign.center),
              const SizedBox(height: 20),

              // Summary Cards
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildCard('Total Farmers', totalFarmers.toString(), Icons.group),
                  _buildCard('Districts', districtCount.toString(), Icons.map),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: farmingTypes.entries.map((entry) {
                  return _buildCard(entry.key, entry.value.toString(), Icons.agriculture);
                }).toList(),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () => _openFarmerRegistration(context),
                icon: const Icon(Icons.app_registration),
                label: const Text("Register Farmer"),
                style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              ),
              const SizedBox(height: 15),
              ElevatedButton.icon(
                onPressed: () => _openFarmerList(context),
                icon: const Icon(Icons.list),
                label: const Text("View Registered Farmers"),
                style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              ),
              const SizedBox(height: 15),
              ElevatedButton.icon(
                onPressed: () async {
                  final command = await VoiceService.listen();
                  if (command != null && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('You said: $command')),
                    );
                  }
                },
                icon: const Icon(Icons.mic),
                label: const Text("Speak"),
                style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              ),
              const SizedBox(height: 15),
              ElevatedButton.icon(
                onPressed: () => _openStatsScreen(context),
                icon: const Icon(Icons.bar_chart),
                label: const Text("View Stats"),
                style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              ),
              const SizedBox(height: 15),
              ElevatedButton.icon(
                onPressed: () async {
                  final farmers = await DatabaseHelper.getAllFarmers();
                  final path = await CSVExporter.exportFarmersToCSV(farmers);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(path != null ? 'Exported to $path' : 'Export failed')),
                    );
                  }
                },
                icon: const Icon(Icons.download),
                label: const Text("Export to CSV"),
                style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCard(String title, String value, IconData icon) {
    return Container(
      width: 140,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.3), blurRadius: 6, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 32, color: Colors.green),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}