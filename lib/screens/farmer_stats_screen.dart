import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/database_helper.dart';

class FarmerStatsScreen extends StatefulWidget {
  const FarmerStatsScreen({super.key});

  @override
  State<FarmerStatsScreen> createState() => _FarmerStatsScreenState();
}

class _FarmerStatsScreenState extends State<FarmerStatsScreen> {
  late Future<Map<String, int>> _typeCountsFuture;

  @override
  void initState() {
    super.initState();
    _typeCountsFuture = DatabaseHelper.instance.getFarmingTypeDistribution();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Farmer Statistics")),
      body: FutureBuilder<Map<String, int>>(
        future: _typeCountsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          final typeCounts = snapshot.data!;
          if (typeCounts.isEmpty) {
            return const Center(child: Text("No data available to show the graph."));
          }

          final keys = typeCounts.keys.toList();

          return Padding(
            padding: const EdgeInsets.all(16),
            child: BarChart(
              BarChartData(
                barGroups: keys.asMap().entries.map((entry) {
                  final index = entry.key;
                  final key = entry.value;
                  return BarChartGroupData(
                    x: index,
                    barRods: [
                      BarChartRodData(
                        toY: typeCounts[key]!.toDouble(),
                        color: Colors.green,
                        width: 18,
                      ),
                    ],
                  );
                }).toList(),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: true),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= keys.length) return const SizedBox.shrink();
                        return Text(
                          keys[index],
                          style: const TextStyle(fontSize: 10),
                        );
                      },
                    ),
                  ),
                ),
                gridData: FlGridData(show: true),
                borderData: FlBorderData(show: true),
              ),
            ),
          );
        },
      ),
    );
  }
}
