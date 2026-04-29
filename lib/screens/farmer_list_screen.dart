import 'package:flutter/material.dart';
import '../services/database_helper.dart';
import '../models/farmer_model.dart';
import 'farmer_edit_screen.dart';

class FarmerListScreen extends StatefulWidget {
  const FarmerListScreen({super.key});

  @override
  State<FarmerListScreen> createState() => _FarmerListScreenState();
}

class _FarmerListScreenState extends State<FarmerListScreen> {
  List<Farmer> allFarmers = [];
  List<Farmer> filteredFarmers = [];
  String searchQuery = '';
  String? selectedType;
  String? selectedDistrict;

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadFarmers();
  }

  Future<void> _loadFarmers() async {
    final farmers = await DatabaseHelper.getAllFarmers();
    setState(() {
      allFarmers = farmers;
      _applyFilters();
    });
  }

  void _applyFilters() {
    final query = searchQuery.toLowerCase();
    setState(() {
      filteredFarmers = allFarmers.where((farmer) {
        final matchesQuery = farmer.name.toLowerCase().contains(query) ||
            farmer.village.toLowerCase().contains(query) ||
            farmer.type.toLowerCase().contains(query);

        final matchesType = selectedType == null || farmer.type == selectedType;
        final matchesDistrict =
            selectedDistrict == null || farmer.district == selectedDistrict;

        return matchesQuery && matchesType && matchesDistrict;
      }).toList();
    });
  }

  void _showOptions(BuildContext context, Farmer farmer) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.edit),
                title: const Text('Edit'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FarmerEditScreen(farmer: farmer),
                    ),
                  ).then((_) => _loadFarmers());
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete),
                title: const Text('Delete'),
                onTap: () async {
                  Navigator.pop(context);
                  await DatabaseHelper.deleteFarmer(farmer.id!);
                  _loadFarmers(); // Refresh the list
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final types = ['All', ...{...allFarmers.map((f) => f.type)}];
    final districts = ['All', ...{...allFarmers.map((f) => f.district)}];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Registered Farmers"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Search by name, village, or type',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (val) {
                searchQuery = val;
                _applyFilters();
              },
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: DropdownButton<String>(
                    value: selectedType ?? 'All',
                    isExpanded: true,
                    items: types.map((type) {
                      return DropdownMenuItem(
                        value: type,
                        child: Text(type),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedType = value == 'All' ? null : value;
                        _applyFilters();
                      });
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButton<String>(
                    value: selectedDistrict ?? 'All',
                    isExpanded: true,
                    items: districts.map((district) {
                      return DropdownMenuItem(
                        value: district,
                        child: Text(district),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedDistrict = value == 'All' ? null : value;
                        _applyFilters();
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: filteredFarmers.isEmpty
                  ? const Center(child: Text("No matching farmers found."))
                  : ListView.builder(
                      itemCount: filteredFarmers.length,
                      itemBuilder: (context, index) {
                        final farmer = filteredFarmers[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          child: ListTile(
                            title: Text(farmer.name),
                            subtitle: Text(
                              "📱 ${farmer.mobile}\n🏡 ${farmer.village}, ${farmer.district}\n🌱 Type: ${farmer.type}",
                            ),
                            isThreeLine: true,
                            onTap: () {
                              _showOptions(context, farmer);
                            },
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
