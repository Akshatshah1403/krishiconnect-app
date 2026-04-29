import 'package:flutter/material.dart';
import '../models/farmer_model.dart';
import '../services/database_helper.dart';

class FarmerRegistrationScreen extends StatefulWidget {
  const FarmerRegistrationScreen({super.key});

  @override
  State<FarmerRegistrationScreen> createState() =>
      _FarmerRegistrationScreenState();
}

class _FarmerRegistrationScreenState extends State<FarmerRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _districtController = TextEditingController();

  String _selectedFarmingType = 'Crop Farming';
  final List<String> farmingTypes = [
    'Crop Farming',
    'Dairy Farming',
    'Poultry',
    'Horticulture',
    'Fishery',
    'Other',
  ];

  void _registerFarmer() async {
    if (_formKey.currentState!.validate()) {
      bool isDuplicate = await DatabaseHelper.isDuplicateFarmer(
        _nameController.text.trim(),
        _phoneController.text.trim(),
      );

      if (isDuplicate) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Duplicate farmer. Already exists!')),
        );
        return;
      }

      Farmer farmer = Farmer(
        name: _nameController.text,
        phone: _phoneController.text,
        address: _addressController.text,
        district: _districtController.text,
        farmingType: _selectedFarmingType, mobile: '', village: '', type: '',
      );

      await DatabaseHelper.instance.insertFarmer(farmer);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Farmer registered successfully!')),
      );

      _formKey.currentState!.reset();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _districtController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Register Farmer'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (value) =>
                    value!.isEmpty ? 'Please enter a name' : null,
              ),
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(labelText: 'Phone'),
                keyboardType: TextInputType.phone,
                validator: (value) =>
                    value!.isEmpty ? 'Please enter a phone number' : null,
              ),
              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(labelText: 'Address'),
                validator: (value) =>
                    value!.isEmpty ? 'Please enter an address' : null,
              ),
              TextFormField(
                controller: _districtController,
                decoration: const InputDecoration(labelText: 'District'),
                validator: (value) =>
                    value!.isEmpty ? 'Please enter a district' : null,
              ),
              DropdownButtonFormField<String>(
                value: _selectedFarmingType,
                decoration: const InputDecoration(labelText: 'Farming Type'),
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedFarmingType = newValue!;
                  });
                },
                items: farmingTypes
                    .map((type) =>
                        DropdownMenuItem(value: type, child: Text(type)))
                    .toList(),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _registerFarmer,
                child: const Text('Register'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
