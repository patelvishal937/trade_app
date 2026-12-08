import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/database/app_database.dart';
import 'core/database/database_provider.dart';
import 'core/settings/settings_providers.dart';
import 'core/settings/settings_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final database = AppDatabase.open();
  // Read before the first frame so the app never flashes the wrong theme.
  final themeMode = parseThemeMode(await SettingsRepository(database).read(SettingsRepository.themeModeKey));

  runApp(
    ProviderScope(
      overrides: [databaseProvider.overrideWithValue(database), initialThemeModeProvider.overrideWithValue(themeMode)],
      child: const TradeApp(),
    ),
  );
}
