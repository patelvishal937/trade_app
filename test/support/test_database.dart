import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:trade_app/core/database/app_database.dart';

AppDatabase openTestDatabase() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(NativeDatabase.memory());
}

Future<AppDatabase> openEmptyTestDatabase() async {
  final db = openTestDatabase();
  await db.delete(db.watchlists).go();
  return db;
}
