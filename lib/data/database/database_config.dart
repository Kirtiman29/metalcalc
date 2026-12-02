import 'dart:io';
import 'package:path_provider/path_provider.dart';

/// Local SQLite database configuration helper for Drift.
abstract final class DatabaseConfig {
  static const String databaseFileName = 'metalcalc.sqlite';

  static Future<File> resolveDatabaseFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}${Platform.pathSeparator}$databaseFileName');
  }
}
