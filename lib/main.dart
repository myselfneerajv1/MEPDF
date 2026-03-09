/// App entry point: initializes all services then launches the app.
///
/// Order matters: Hive → Database → DeviceTier → runApp
/// Reference: TAD §app-init, STATE_MANAGEMENT §2.3
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app.dart';
import 'core/constants/app_constants.dart';
import 'core/utils/app_logger.dart';
import 'core/utils/device_tier.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock orientation to portrait (optional – remove for tablet support)
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set system UI style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  AppLogger.info('Initializing PDF Pro Editor...');

  // 1. Initialize Hive for local key-value storage
  await Hive.initFlutter();
  await Hive.openBox(AppConstants.hiveSettingsBox);
  await Hive.openBox(AppConstants.hiveDailyLimitsBox);
  AppLogger.info('Hive initialized');

  // 2. Detect device tier for performance adaptation
  await DeviceTierDetector.detect();
  AppLogger.info('Device tier: ${DeviceTierDetector.current}');

  // 3. Launch app inside ProviderScope (Riverpod root)
  runApp(
    const ProviderScope(
      child: PdfProApp(),
    ),
  );
}
