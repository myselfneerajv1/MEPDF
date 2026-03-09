/// Device tier detection for performance-adaptive features.
///
/// Classifies device as budget/mid/high based on RAM.
/// Used to adjust image quality, cache sizes, and animation complexity.
///
/// Reference: PERF_optimization.md §2
library;

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';

enum DeviceTier {
  budget, // ≤ 3GB RAM
  mid, // 3-6GB RAM
  high, // > 6GB RAM
}

class DeviceTierDetector {
  static DeviceTier? _cached;

  /// Get the device tier (cached after first call)
  static Future<DeviceTier> detect() async {
    if (_cached != null) return _cached!;

    try {
      final info = await DeviceInfoPlugin().androidInfo;
      // Use SDK version as tier heuristic (more sophisticated detection in Phase 1)
      final sdkInt = info.version.sdkInt;

      if (sdkInt < 28) {
        _cached = DeviceTier.budget;
      } else if (sdkInt < 31) {
        _cached = DeviceTier.mid;
      } else {
        _cached = DeviceTier.high;
      }
    } catch (e) {
      debugPrint('DeviceTierDetector error: $e');
      _cached = DeviceTier.mid; // Default fallback
    }

    return _cached!;
  }

  /// Synchronous getter (only valid after detect() called)
  static DeviceTier get current => _cached ?? DeviceTier.mid;

  /// Performance settings per tier
  static int get thumbnailCacheSize => switch (current) {
        DeviceTier.budget => 20,
        DeviceTier.mid => 50,
        DeviceTier.high => 100,
      };

  static int get maxConcurrentOperations => switch (current) {
        DeviceTier.budget => 1,
        DeviceTier.mid => 2,
        DeviceTier.high => 4,
      };

  static double get imageQuality => switch (current) {
        DeviceTier.budget => 0.5,
        DeviceTier.mid => 0.75,
        DeviceTier.high => 1.0,
      };
}
