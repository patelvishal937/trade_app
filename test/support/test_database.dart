import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:trade_app/core/database/app_database.dart';

/// A fresh in-memory database with the same schema and seed as the app.
AppDatabase openTestDatabase() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(NativeDatabase.memory());
}

/// Like [openTestDatabase], without the starter watchlist, for tests that
/// count watchlists from zero.
Future<AppDatabase> openEmptyTestDatabase() async {
  final db = openTestDatabase();
  await db.delete(db.watchlists).go();
  return db;
}
