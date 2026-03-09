/// Root MaterialApp with GoRouter, theme, and l10n.
///
/// Watches theme provider to switch light/dark/AMOLED.
/// Reference: TAD §app-root, UI/UX §2.1
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'presentation/navigation/app_router.dart';
import 'presentation/providers/core/theme_provider.dart';

class PdfProApp extends ConsumerWidget {
  const PdfProApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'PDF Pro',
      debugShowCheckedModeBanner: false,

      // Theme
      theme: AppTheme.light(),
      darkTheme: themeMode == AppThemeMode.amoled
          ? AppTheme.amoled()
          : AppTheme.dark(),
      themeMode: switch (themeMode) {
        AppThemeMode.light => ThemeMode.light,
        AppThemeMode.dark => ThemeMode.dark,
        AppThemeMode.amoled => ThemeMode.dark,
        AppThemeMode.system => ThemeMode.system,
      },

      // Routing
      routerConfig: router,
    );
  }
}
