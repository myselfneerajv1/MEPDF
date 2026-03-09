/// App-wide constants: limits, timeouts, sizing.
///
/// All magic numbers live here. Never hardcode values in widgets.
/// Reference: PRD, MONETIZATION, PERF docs
library;

class AppConstants {
  AppConstants._();

  // ── App Info ──
  static const String appName = 'PDF Pro';
  static const String packageName = 'com.pdfpro.pdf_pro_editor';
  static const String supportEmail = 'support@pdfpro.app';

  // ── Daily Limits (Free Tier) ──
  static const int dailyMergeLimit = 3;
  static const int dailySplitLimit = 3;
  static const int dailyCompressLimit = 3;
  static const int dailyConvertLimit = 3;
  static const int dailyScanLimit = 5;

  // ── Performance ──
  static const Duration splashMinDuration = Duration(milliseconds: 1500);
  static const Duration searchDebounce = Duration(milliseconds: 300);
  static const Duration autoSaveInterval = Duration(seconds: 30);
  static const Duration sessionTimeout = Duration(minutes: 5);
  static const int maxFileSizeMb = 200;
  static const int thumbnailSize = 150; // px

  // ── UI Sizing ──
  static const double minTouchTarget = 48.0;
  static const double borderRadius = 12.0;
  static const double borderRadiusLg = 16.0;
  static const double cardElevation = 2.0;
  static const double toolbarHeight = 56.0;

  // ── Pagination ──
  static const int recentFilesLimit = 20;
  static const int searchResultsLimit = 50;
  static const int maxSignaturesFree = 2;
  static const int maxSignaturesPremium = 10;

  // ── Database ──
  static const String dbName = 'pdf_pro.db';
  static const int dbVersion = 1;
  static const String hiveSettingsBox = 'settings';
  static const String hiveDailyLimitsBox = 'daily_limits';

  // ── Analytics ──
  static const int analyticsRetentionDays = 90;
  static const int analyticsEventSampleRate = 5;
}
