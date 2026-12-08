import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/settings/settings_providers.dart';
import '../core/theme/app_theme.dart';
import 'router.dart';

class TradeApp extends ConsumerStatefulWidget {
  const TradeApp({super.key, this.initialLocation});

  /// Where the app opens; tests start on a specific screen.
  final String? initialLocation;

  @override
  ConsumerState<TradeApp> createState() => _TradeAppState();
}

class _TradeAppState extends ConsumerState<TradeApp> {
  // Created once, so theme changes do not reset navigation.
  late final GoRouter _router = widget.initialLocation == null
      ? buildRouter()
      : buildRouter(initialLocation: widget.initialLocation!);

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Trade',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ref.watch(themeModeProvider),
      routerConfig: _router,
    );
  }
}
