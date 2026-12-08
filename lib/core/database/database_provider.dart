import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_database.dart';

/// The open database. `main.dart` overrides it with the on-device file;
/// tests override it with an in-memory database. Reading it without an
/// override is a setup bug, so it fails loudly.
final databaseProvider = Provider<AppDatabase>((ref) {
  throw UnimplementedError('databaseProvider must be overridden in main() or in tests');
});
