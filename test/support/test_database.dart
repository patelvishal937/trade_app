import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:trade_app/core/database/app_database.dart';

/// A fresh in-memory database with the same schema and seed as the app.
AppDatabase openTestDatabase() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(NativeDatabase.memory());
}
