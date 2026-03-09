/// Hive-based settings service for app preferences.
///
/// Persists: theme mode, default sort, first launch flag, auto-purge days.
/// Reference: TAD §local-storage, STATE_MANAGEMENT §7
library;

import 'package:hive_flutter/hive_flutter.dart';
import 'package:pdf_pro_editor/core/constants/app_constants.dart';

class SettingsService {
  static const _boxName = AppConstants.hiveSettingsBox;

  late final Box _box;

  Future<void> init() async {
    _box = await Hive.openBox(_boxName);
  }

  // ── Theme ──
  String get themeMode => _box.get('themeMode', defaultValue: 'system');
  set themeMode(String value) => _box.put('themeMode', value);

  // ── Sort ──
  String get defaultSort => _box.get('defaultSort', defaultValue: 'date');
  set defaultSort(String value) => _box.put('defaultSort', value);

  // ── First Launch ──
  bool get isFirstLaunch => _box.get('isFirstLaunch', defaultValue: true);
  set isFirstLaunch(bool value) => _box.put('isFirstLaunch', value);

  // ── Recycle Bin ──
  int get autoPurgeDays => _box.get('autoPurgeDays', defaultValue: 30);
  set autoPurgeDays(int value) => _box.put('autoPurgeDays', value);

  // ── Reading ──
  String get defaultReadingMode =>
      _box.get('defaultReadingMode', defaultValue: 'day');
  set defaultReadingMode(String value) => _box.put('defaultReadingMode', value);

  bool get rememberLastPage => _box.get('rememberLastPage', defaultValue: true);
  set rememberLastPage(bool value) => _box.put('rememberLastPage', value);

  // ── Notifications ──
  bool get showScanNotification =>
      _box.get('showScanNotification', defaultValue: true);
  set showScanNotification(bool value) =>
      _box.put('showScanNotification', value);

  // ── Clear all settings ──
  Future<void> clearAll() async {
    await _box.clear();
  }
}
