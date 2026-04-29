import 'package:flutter/material.dart';
import '../services/database_helper.dart';
import 'dashboard_screen.dart';

class LanguageSelectionScreen extends StatelessWidget {
  final List<String> languages = ['English', 'Hindi', 'Marathi'];

  void _onSelectLanguage(BuildContext context, String lang) async {
    await DatabaseHelper.instance.saveLanguage(lang);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const DashboardScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select Your Language')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Choose a language to continue:', style: TextStyle(fontSize: 20)),
            const SizedBox(height: 20),
            for (var lang in languages)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: ElevatedButton(
                  onPressed: () => _onSelectLanguage(context, lang),
                  child: Text(lang, style: const TextStyle(fontSize: 18)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}