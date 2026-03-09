/// GoRouter configuration with tab shell + viewer + tool routes.
///
/// Reference: TAD §routing, route_paths.dart
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:pdf_pro_editor/core/constants/route_paths.dart';
import 'package:pdf_pro_editor/presentation/screens/home/home_screen.dart';
import 'package:pdf_pro_editor/presentation/screens/browser/file_browser_screen.dart';
import 'package:pdf_pro_editor/presentation/screens/browser/recycle_bin_screen.dart';
import 'package:pdf_pro_editor/presentation/screens/settings/settings_screen.dart';
import 'package:pdf_pro_editor/presentation/screens/settings/about_screen.dart';
import 'package:pdf_pro_editor/presentation/screens/viewer/pdf_viewer_screen.dart';
import 'package:pdf_pro_editor/presentation/screens/tools/merge_screen.dart';
import 'package:pdf_pro_editor/presentation/screens/tools/split_screen.dart';
import 'package:pdf_pro_editor/presentation/screens/tools/compress_screen.dart';
import 'package:pdf_pro_editor/presentation/screens/tools/image_to_pdf_screen.dart';
import 'package:pdf_pro_editor/presentation/screens/tools/scan_screen.dart';
import 'package:pdf_pro_editor/presentation/screens/tools/encrypt_screen.dart';
import 'package:pdf_pro_editor/presentation/screens/tools/watermark_screen.dart';
import 'shell_scaffold.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: RoutePaths.home,
    routes: [
      // ── Bottom Navigation Shell ──
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => ShellScaffold(child: child),
        routes: [
          GoRoute(
            path: RoutePaths.home,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: HomeScreen(),
            ),
          ),
          GoRoute(
            path: RoutePaths.browser,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: FileBrowserScreen(),
            ),
          ),
          GoRoute(
            path: RoutePaths.settings,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: SettingsScreen(),
            ),
          ),
        ],
      ),

      // ── PDF Viewer ──
      GoRoute(
        path: RoutePaths.viewer,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final path = state.uri.queryParameters['path'] ?? '';
          return PdfViewerScreen(filePath: path);
        },
      ),

      // ── Tools ──
      GoRoute(
        path: RoutePaths.merge,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const MergeScreen(),
      ),
      GoRoute(
        path: RoutePaths.split,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SplitScreen(),
      ),
      GoRoute(
        path: RoutePaths.compress,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const CompressScreen(),
      ),
      GoRoute(
        path: RoutePaths.imageToPdf,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ImageToPdfScreen(),
      ),
      GoRoute(
        path: RoutePaths.scan,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ScanScreen(),
      ),
      GoRoute(
        path: RoutePaths.encrypt,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const EncryptScreen(),
      ),
      GoRoute(
        path: RoutePaths.watermark,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const WatermarkScreen(),
      ),

      // ── File Management ──
      GoRoute(
        path: '/recycle-bin',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const RecycleBinScreen(),
      ),

      // ── About ──
      GoRoute(
        path: RoutePaths.about,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const AboutScreen(),
      ),
    ],
  );
});
