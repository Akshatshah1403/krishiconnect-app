import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:csv/csv.dart';
import '../models/farmer_model.dart';

class CSVExporter {
  static Future<String?> exportFarmersToCSV(List<Farmer> farmers) async {
    try {
      final headers = ['Name', 'Mobile', 'Village', 'District', 'Type'];
      final rows = [headers];

      for (var farmer in farmers) {
        rows.add([
          farmer.name,
          farmer.mobile,
          farmer.village,
          farmer.district,
          farmer.type
        ]);
      }

      final csvData = const ListToCsvConverter().convert(rows);
      final dir = await getExternalStorageDirectory();
      final file = File('${dir!.path}/krishi_farmers.csv');

      await file.writeAsString(csvData);
      return file.path;
    } catch (e) {
      return null;
    }
  }
}
