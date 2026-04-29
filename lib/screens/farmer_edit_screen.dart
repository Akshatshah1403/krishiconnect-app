import 'package:flutter/material.dart';
import '../models/farmer_model.dart';
import '../services/database_helper.dart';

class FarmerEditScreen extends StatefulWidget {
  final Farmer farmer;

  const FarmerEditScreen({super.key, required this.farmer});

  @override
  State<FarmerEditScreen> createState() => _FarmerEditScreenState();
}

class _FarmerEditScreenState extends State<FarmerEditScreen> {
  late TextEditingController _nameController;
  late TextEditingController _mobileController;
  late TextEditingController _villageController;
  late TextEditingController _districtController;
  String? _selectedType;

  final _formKey = GlobalKey<FormState>();
  final List<String> _types = ['Crop Farming', 'Dairy', 'Poultry', 'Horticulture'];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.farmer.name);
    _mobileController = TextEditingController(text: widget.farmer.mobile);
    _villageController = TextEditingController(text: widget.farmer.village);
    _districtController = TextEditingController(text: widget.farmer.district);
    _selectedType = widget.farmer.type;
  }

  void _updateFarmer() async {
    if (_formKey.currentState!.validate()) {
      Farmer updatedFarmer = Farmer(
        id: widget.farmer.id,
        name: _nameController.text,
        mobile: _mobileController.text,
        village: _villageController.text,
        district: _districtController.text,
        type: _selectedType!, phone: '', address: '', farmingType: '',
      );

      await DatabaseHelper.updateFarmer(updatedFarmer);
      Navigator.pop(context); // Go back to list
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Farmer')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (value) => value!.isEmpty ? 'Enter name' : null,
              ),
              TextFormField(
                controller: _mobileController,
                decoration: const InputDecoration(labelText: 'Mobile Number'),
                keyboardType: TextInputType.phone,
                validator: (value) => value!.length != 10 ? 'Enter valid number' : null,
              ),
              TextFormField(
                controller: _villageController,
                decoration: const InputDecoration(labelText: 'Village'),
                validator: (value) => value!.isEmpty ? 'Enter village' : null,
              ),
              TextFormField(
                controller: _districtController,
                decoration: const InputDecoration(labelText: 'District'),
                validator: (value) => value!.isEmpty ? 'Enter district' : null,
              ),
              DropdownButtonFormField<String>(
                value: _selectedType,
                decoration: const InputDecoration(labelText: 'Farming Type'),
                items: _types.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                onChanged: (val) => setState(() => _selectedType = val),
                validator: (value) => value == null ? 'Select type' : null,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _updateFarmer,
                child: const Text('Update Farmer'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
