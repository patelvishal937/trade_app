import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/database_provider.dart';
import 'settings_repository.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(ref.watch(databaseProvider)),
);

/// The theme mode saved on disk, read in `main()` before the first frame so
/// the app never flashes the wrong theme at startup.
final initialThemeModeProvider = Provider<ThemeMode>((ref) => ThemeMode.system);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ref.read(initialThemeModeProvider);

  void set(ThemeMode mode) {
    if (mode == state) return;
    state = mode;
    unawaited(_persist(mode));
  }

  Future<void> _persist(ThemeMode mode) async {
    try {
      await ref.read(settingsRepositoryProvider).write(SettingsRepository.themeModeKey, mode.name);
    } on Exception catch (error) {
      // The choice still applies for this session; it just won't survive a restart.
      debugPrint('Could not save theme mode: $error');
    }
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);

/// Parses a stored theme mode name, defaulting to [ThemeMode.system].
ThemeMode parseThemeMode(String? name) =>
    ThemeMode.values.firstWhere((mode) => mode.name == name, orElse: () => ThemeMode.system);
