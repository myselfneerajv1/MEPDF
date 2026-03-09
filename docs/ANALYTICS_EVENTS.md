# 📊 PDF PRO Editor – Analytics & Event Tracking Specification
## Privacy-First Local Analytics – Extended Edition

**Version:** 7.1.0 | **Last Updated:** March 2026  
**Context:** Offline-first, zero-backend, privacy-focused | Local-only event storage  
**Source:** Synthesized from PRD (KPIs), TAD (architecture), monetization (funnels), security (privacy), and database schema

---

## 📋 TABLE OF CONTENTS
1. [Analytics Philosophy](#1-analytics-philosophy)
2. [Event Taxonomy](#2-event-taxonomy)
3. [Complete Event Catalog](#3-complete-event-catalog)
4. [Event Implementation](#4-event-implementation)
5. [User Funnels](#5-user-funnels)
6. [Session Tracking](#6-session-tracking)
7. [Feature Usage Metrics](#7-feature-usage-metrics)
8. [Error & Crash Analytics](#8-error--crash-analytics)
9. [Performance Metrics Collection](#9-performance-metrics-collection)
10. [Revenue Analytics](#10-revenue-analytics)
11. [Privacy Compliance](#11-privacy-compliance)
12. [Analytics Workflow Diagrams](#12-analytics-workflow-diagrams)

---

## 1. ANALYTICS PHILOSOPHY

### 1.1 Privacy-First Approach

| **Principle** | **Implementation** | **Rationale** |
|---|---|---|
| **100% local storage** | Events stored in Drift DB + Hive, never transmitted | Zero-backend architecture, user privacy |
| **No user identifiers** | No device ID, no GAID, no fingerprinting | "No data collection" in Play Store listing |
| **Aggregate only** | Calculate metrics locally, show in dev-only screen | Individual behavior tracking unnecessary |
| **Opt-in cloud (future)** | If analytics backend added later, requires explicit consent | GDPR + trust |
| **Dev dashboard** | Hidden screen (`Settings → About → tap 7×`) | Developer can view stats during testing |

### 1.2 What We Track vs What We Don't

| **✅ We Track (Locally)** | **❌ We Never Track** |
|---|---|
| Which tools are used most | File names or content |
| How many PDFs opened per session | What users read or search |
| Session duration (aggregate) | Individual user behavior patterns |
| Error types and frequency | User location or device identity |
| Premium conversion points | Personal information |
| Feature discovery rate | Browsing or navigation patterns |
| App performance metrics | Anything transmitted to a server |

---

## 2. EVENT TAXONOMY

### 2.1 Event Naming Convention

```
[category]_[action]_[target]

Examples:
  app_launch_cold          → App launched (cold start)
  pdf_open_success         → PDF opened successfully
  tool_merge_start         → Merge operation started
  tool_merge_complete      → Merge completed
  tool_merge_fail          → Merge failed
  premium_gate_shown       → Premium gate dialog displayed
  premium_purchase_start   → User tapped subscribe
  error_file_notfound      → File not found error
  ui_theme_changed         → Theme preference changed
```

### 2.2 Event Categories

| **Category** | **Prefix** | **Purpose** | **Example Count** |
|---|---|---|---|
| App Lifecycle | `app_` | Launch, background, foreground, crash | 6 |
| PDF Operations | `pdf_` | Open, close, read, bookmark, search | 10 |
| Tool Usage | `tool_` | Merge, split, compress, convert, scan | 24 |
| Editor | `editor_` | Annotation types, save, undo/redo | 10 |
| Premium | `premium_` | Gate shown, ad watched, purchase flow | 8 |
| Settings | `settings_` | Theme, language, security changes | 6 |
| Error | `error_` | Error types with codes | 8 |
| Performance | `perf_` | Startup time, operation duration | 6 |
| **Total** | | | **~78 events** |

---

## 3. COMPLETE EVENT CATALOG

### 3.1 App Lifecycle Events

| **Event** | **Properties** | **Trigger** |
|---|---|---|
| `app_launch_cold` | `duration_ms`, `device_tier` | App starts from killed state |
| `app_launch_warm` | `duration_ms` | App resumes from background |
| `app_background` | `session_duration_s` | User leaves app |
| `app_foreground` | `time_in_background_s` | User returns to app |
| `app_update_detected` | `from_version`, `to_version` | First launch after update |
| `app_onboarding_complete` | `steps_completed` | Onboarding flow finished |

### 3.2 PDF Operation Events

| **Event** | **Properties** | **Trigger** |
|---|---|---|
| `pdf_open_success` | `page_count`, `size_mb`, `encrypted`, `duration_ms` | PDF opened successfully |
| `pdf_open_fail` | `error_code`, `size_mb` | PDF failed to open |
| `pdf_close` | `pages_viewed`, `time_spent_s`, `bookmarks_added` | PDF closed |
| `pdf_page_view` | `page_number`, `total_pages` | User views a page (sampled: every 5th) |
| `pdf_bookmark_add` | `page_number` | Bookmark created |
| `pdf_bookmark_remove` | `page_number` | Bookmark removed |
| `pdf_search` | `results_count`, `duration_ms` | Text search executed |
| `pdf_reading_mode` | `mode` (day/night/sepia) | Reading mode changed |
| `pdf_zoom` | `level` | Zoom changed (sampled) |
| `pdf_share` | `size_mb` | PDF shared externally |

### 3.3 Tool Usage Events

| **Event** | **Properties** | **Trigger** |
|---|---|---|
| `tool_merge_start` | `file_count` | Merge initiated |
| `tool_merge_complete` | `file_count`, `output_size_mb`, `duration_ms` | Merge successful |
| `tool_merge_fail` | `error_code`, `file_count` | Merge failed |
| `tool_split_start` | `page_range` | Split initiated |
| `tool_split_complete` | `output_count`, `duration_ms` | Split successful |
| `tool_split_fail` | `error_code` | Split failed |
| `tool_compress_start` | `quality`, `input_size_mb` | Compress initiated |
| `tool_compress_complete` | `input_size_mb`, `output_size_mb`, `ratio_pct`, `duration_ms` | Compress successful |
| `tool_compress_fail` | `error_code` | Compress failed |
| `tool_image_to_pdf_start` | `image_count` | Conversion started |
| `tool_image_to_pdf_complete` | `image_count`, `duration_ms` | Conversion done |
| `tool_image_to_pdf_fail` | `error_code` | Conversion failed |
| `tool_pdf_to_image_start` | `page_count` | Export started |
| `tool_pdf_to_image_complete` | `page_count`, `duration_ms` | Export done |
| `tool_ocr_start` | `page_count` | OCR started |
| `tool_ocr_complete` | `text_length`, `duration_ms` | OCR done |
| `tool_ocr_fail` | `error_code` | OCR failed |
| `tool_encrypt_start` | — | Password add started |
| `tool_encrypt_complete` | `duration_ms` | Password added |
| `tool_decrypt_complete` | `duration_ms` | Password removed |
| `tool_watermark_complete` | `type` (text/image), `duration_ms` | Watermark added |
| `tool_scan_capture` | `page_number` | Scanner page captured |
| `tool_scan_complete` | `page_count`, `duration_ms` | Scan saved as PDF |
| `tool_scan_fail` | `error_code` | Scan failed |

### 3.4 Editor Events

| **Event** | **Properties** | **Trigger** |
|---|---|---|
| `editor_open` | `page_count`, `existing_annotations` | Editor screen opened |
| `editor_annotation_add` | `type` (highlight/draw/text/image/signature/shape) | Annotation created |
| `editor_annotation_delete` | `type` | Annotation deleted |
| `editor_tool_switch` | `from_tool`, `to_tool` | Tool changed |
| `editor_undo` | `remaining_actions` | Undo triggered |
| `editor_redo` | `remaining_actions` | Redo triggered |
| `editor_save_success` | `annotation_count`, `duration_ms` | Save completed |
| `editor_save_fail` | `error_code` | Save failed |
| `editor_auto_save` | `annotation_count` | Auto-save triggered |
| `editor_discard` | `unsaved_count` | Changes discarded |

### 3.5 Premium & Revenue Events

| **Event** | **Properties** | **Trigger** |
|---|---|---|
| `premium_gate_shown` | `trigger` (limit/batch/manual), `operation` | Paywall displayed |
| `premium_gate_dismissed` | `trigger` | User closed paywall |
| `premium_ad_watch_start` | `operation` | Rewarded ad started |
| `premium_ad_watch_complete` | `operation`, `bonus_granted` | Rewarded ad completed |
| `premium_purchase_start` | `product_id`, `price` | Subscribe button tapped |
| `premium_purchase_complete` | `product_id`, `price` | Purchase verified |
| `premium_purchase_fail` | `error_code` | Purchase failed |
| `premium_restore` | `restored` (bool) | Restore purchases tapped |

### 3.6 Settings Events

| **Event** | **Properties** | **Trigger** |
|---|---|---|
| `settings_theme_changed` | `theme` (light/dark/amoled/system) | Theme changed |
| `settings_language_changed` | `language_code` | Language changed |
| `settings_view_changed` | `view` (list/grid) | File view changed |
| `settings_app_lock_enabled` | — | App lock turned on |
| `settings_app_lock_disabled` | — | App lock turned off |
| `settings_data_cleared` | — | Clear all data tapped |

### 3.7 Error Events

| **Event** | **Properties** | **Trigger** |
|---|---|---|
| `error_file_not_found` | `extension` | File moved/deleted |
| `error_storage_full` | `available_mb` | Storage insufficient |
| `error_permission_denied` | `permission_type` | Permission not granted |
| `error_pdf_corrupted` | `size_mb` | PDF failed to parse |
| `error_pdf_password` | `attempts` | Wrong password entered |
| `error_out_of_memory` | `device_ram_mb`, `used_mb` | OOM condition |
| `error_operation_timeout` | `operation`, `duration_ms` | Operation took too long |
| `error_unknown` | `error_code`, `stack_hash` | Unexpected error |

### 3.8 Performance Events

| **Event** | **Properties** | **Trigger** |
|---|---|---|
| `perf_cold_start` | `duration_ms`, `device_tier` | App cold start measured |
| `perf_pdf_open` | `duration_ms`, `page_count`, `size_mb` | PDF open time measured |
| `perf_tool_duration` | `tool`, `duration_ms`, `input_size` | Tool operation measured |
| `perf_frame_jank` | `p95_ms`, `jank_pct` | Jank report generated |
| `perf_memory_peak` | `rss_mb`, `screen` | Peak memory recorded |
| `perf_db_query` | `query_name`, `duration_ms` | Slow query detected (>100ms) |

---

## 4. EVENT IMPLEMENTATION

### 4.1 Analytics Service

```dart
/// Privacy-first local analytics service
/// All events stored in Drift DB, never transmitted
class AnalyticsService {
  final AppDatabase _db;
  final Map<String, int> _sessionCounters = {};

  AnalyticsService(this._db);

  /// Log an event to local database
  Future<void> log(AnalyticsEvent event) async {
    // Skip in tests
    if (kTestMode) return;

    await _db.analyticsDao.insert(AnalyticsEntryCompanion.insert(
      eventName: event.name,
      properties: Value(jsonEncode(event.properties)),
      timestamp: Value(DateTime.now()),
      sessionId: Value(_currentSessionId),
    ));

    // Debug logging
    if (kDebugMode) {
      debugPrint('[Analytics] ${event.name}: ${event.properties}');
    }
  }

  /// Increment a session counter (for rate-limited events)
  void incrementCounter(String key) {
    _sessionCounters[key] = (_sessionCounters[key] ?? 0) + 1;
  }

  /// Get counter value
  int getCounter(String key) => _sessionCounters[key] ?? 0;

  /// Log only every Nth occurrence (sampling)
  Future<void> logSampled(AnalyticsEvent event, {int sampleRate = 5}) async {
    incrementCounter(event.name);
    if (getCounter(event.name) % sampleRate == 0) {
      await log(event);
    }
  }
}

@freezed
class AnalyticsEvent with _$AnalyticsEvent {
  const factory AnalyticsEvent({
    required String name,
    @Default({}) Map<String, dynamic> properties,
  }) = _AnalyticsEvent;
}
```

### 4.2 Analytics DB Table

```dart
/// Lightweight analytics storage table
class AnalyticsEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get eventName => text().withLength(max: 60)();
  TextColumn get properties => text().withDefault(const Constant('{}'))();
  DateTimeColumn get timestamp => dateTime().withDefault(currentDateAndTime)();
  TextColumn get sessionId => text().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [];
}
```

### 4.3 Riverpod Provider

```dart
@Riverpod(keepAlive: true)
AnalyticsService analytics(AnalyticsRef ref) {
  return AnalyticsService(ref.read(appDatabaseProvider));
}

// Usage in providers/widgets:
ref.read(analyticsProvider).log(AnalyticsEvent(
  name: 'tool_merge_complete',
  properties: {
    'file_count': 3,
    'output_size_mb': 5.2,
    'duration_ms': 4500,
  },
));
```

### 4.4 Convenience Extensions

```dart
extension AnalyticsX on AnalyticsService {
  // App lifecycle
  void logColdStart(int durationMs, String tier) => log(AnalyticsEvent(
    name: 'app_launch_cold',
    properties: {'duration_ms': durationMs, 'device_tier': tier},
  ));

  // PDF operations
  void logPdfOpen(int pages, double sizeMb, int durationMs) => log(AnalyticsEvent(
    name: 'pdf_open_success',
    properties: {'page_count': pages, 'size_mb': sizeMb, 'duration_ms': durationMs},
  ));

  // Tool operations
  void logToolComplete(String tool, int durationMs, {Map<String, dynamic>? extra}) {
    log(AnalyticsEvent(
      name: 'tool_${tool}_complete',
      properties: {'duration_ms': durationMs, ...?extra},
    ));
  }

  void logToolFail(String tool, String errorCode) => log(AnalyticsEvent(
    name: 'tool_${tool}_fail',
    properties: {'error_code': errorCode},
  ));

  // Premium
  void logPremiumGate(String trigger, String operation) => log(AnalyticsEvent(
    name: 'premium_gate_shown',
    properties: {'trigger': trigger, 'operation': operation},
  ));

  // Errors
  void logError(String type, {Map<String, dynamic>? extra}) => log(AnalyticsEvent(
    name: 'error_$type',
    properties: extra ?? {},
  ));
}
```

---

## 5. USER FUNNELS

### 5.1 Onboarding Funnel

| **Step** | **Event** | **Expected %** |
|---|---|---|
| App installed | (Play Store) | 100% |
| App opened | `app_launch_cold` | 95% |
| Onboarding started | `app_onboarding_complete` (steps=0) | 90% |
| Permission granted | `settings_permission_granted` | 80% |
| First PDF opened | `pdf_open_success` (first ever) | 60% |
| Onboarding completed | `app_onboarding_complete` (steps=all) | 75% |

### 5.2 Tool Adoption Funnel

| **Step** | **Event** | **Expected %** |
|---|---|---|
| Home screen viewed | `app_launch_cold` | 100% |
| Tool tapped | `tool_{name}_start` | 30% |
| Files selected | (implicit from start) | 25% |
| Operation completed | `tool_{name}_complete` | 22% |
| Second tool used (different) | Different `tool_*_start` | 15% |
| Third session with tools | 3rd session with tool events | 10% |

### 5.3 Premium Conversion Funnel

| **Step** | **Event** | **Expected %** |
|---|---|---|
| Daily limit reached | `premium_gate_shown` (trigger=limit) | 100% of gate viewers |
| Watched rewarded ad | `premium_ad_watch_complete` | 40% |
| Saw paywall | `premium_gate_shown` (trigger=manual) | 30% |
| Tapped subscribe | `premium_purchase_start` | 15% |
| Purchase completed | `premium_purchase_complete` | 5% |
| Retained 30 days | Still premium at D30 | 70% of purchasers |

---

## 6. SESSION TRACKING

### 6.1 Session Definition

```dart
class SessionManager {
  static const _sessionTimeout = Duration(minutes: 5);
  static String? _currentSessionId;
  static DateTime _lastActivity = DateTime.now();

  /// Generate or continue session
  static String get sessionId {
    final now = DateTime.now();
    if (_currentSessionId == null ||
        now.difference(_lastActivity) > _sessionTimeout) {
      // New session
      _currentSessionId = '${now.millisecondsSinceEpoch}';
    }
    _lastActivity = now;
    return _currentSessionId!;
  }
}
```

### 6.2 Session Metrics (Calculated Locally)

| **Metric** | **Calculation** | **Storage** |
|---|---|---|
| Session count (today) | Count unique `session_id` in analytics today | Query |
| Session duration | `app_background.timestamp` - `app_launch.timestamp` | Derived |
| PDFs per session | Count `pdf_open_success` per session | Query |
| Tools per session | Count `tool_*_start` per session | Query |
| Screens visited | Count unique event categories per session | Query |

---

## 7. FEATURE USAGE METRICS

### 7.1 Feature Adoption Dashboard (Dev-Only)

```dart
/// Hidden dev screen: Settings → About → tap version 7 times
class AnalyticsDashboard extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(analyticsStatsProvider);

    return stats.when(
      data: (s) => ListView(children: [
        _StatCard('Total Sessions', '${s.totalSessions}'),
        _StatCard('PDFs Opened', '${s.pdfsOpened}'),
        _StatCard('Most Used Tool', s.topTool),
        _StatCard('Avg Session Duration', '${s.avgSessionMinutes}m'),
        _StatCard('Premium Gates Shown', '${s.premiumGatesShown}'),
        _StatCard('Ads Watched', '${s.rewardedAdsWatched}'),
        _StatCard('Errors (7 days)', '${s.errorsLast7Days}'),
        _StatCard('Top Error', s.topError),
        _Divider(),
        _SectionTitle('Tool Usage (30 days)'),
        ...s.toolUsage.entries.map((e) =>
          _BarStat(e.key, e.value, s.toolUsage.values.reduce(max)),
        ),
      ]),
      loading: () => const CircularProgressIndicator(),
      error: (e, _) => Text('Error: $e'),
    );
  }
}
```

### 7.2 Analytics Stats Provider

```dart
@riverpod
Future<AnalyticsStats> analyticsStats(AnalyticsStatsRef ref) async {
  final dao = ref.read(analyticsDaoProvider);
  final now = DateTime.now();
  final thirtyDaysAgo = now.subtract(const Duration(days: 30));
  final sevenDaysAgo = now.subtract(const Duration(days: 7));

  // Tool usage breakdown
  final toolEvents = await dao.getEventsByPrefix('tool_', since: thirtyDaysAgo);
  final toolCounts = <String, int>{};
  for (final event in toolEvents) {
    final tool = event.eventName.split('_')[1]; // tool_merge_start → merge
    toolCounts[tool] = (toolCounts[tool] ?? 0) + 1;
  }

  // Error counts
  final errors = await dao.getEventsByPrefix('error_', since: sevenDaysAgo);
  final errorCounts = <String, int>{};
  for (final e in errors) {
    errorCounts[e.eventName] = (errorCounts[e.eventName] ?? 0) + 1;
  }

  return AnalyticsStats(
    totalSessions: await dao.countUniqueSessions(since: thirtyDaysAgo),
    pdfsOpened: await dao.countEvents('pdf_open_success', since: thirtyDaysAgo),
    topTool: toolCounts.entries.isEmpty ? 'none' :
      (toolCounts.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).first.key,
    avgSessionMinutes: await _calculateAvgSession(dao, thirtyDaysAgo),
    premiumGatesShown: await dao.countEvents('premium_gate_shown', since: thirtyDaysAgo),
    rewardedAdsWatched: await dao.countEvents('premium_ad_watch_complete', since: thirtyDaysAgo),
    errorsLast7Days: errors.length,
    topError: errorCounts.entries.isEmpty ? 'none' :
      (errorCounts.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).first.key,
    toolUsage: toolCounts,
  );
}
```

---

## 8. ERROR & CRASH ANALYTICS

### 8.1 Error Aggregation

```dart
/// Aggregates errors for dev dashboard
class ErrorAnalytics {
  static Future<List<ErrorSummary>> getTopErrors(
    AnalyticsDao dao, {
    int days = 7,
    int limit = 10,
  }) async {
    final since = DateTime.now().subtract(Duration(days: days));
    final errors = await dao.getEventsByPrefix('error_', since: since);

    final grouped = <String, List<AnalyticsEntry>>{};
    for (final e in errors) {
      (grouped[e.eventName] ??= []).add(e);
    }

    final summaries = grouped.entries.map((entry) => ErrorSummary(
      errorType: entry.key,
      count: entry.value.length,
      lastOccurred: entry.value.map((e) => e.timestamp).reduce(
        (a, b) => a.isAfter(b) ? a : b,
      ),
      sampleProperties: jsonDecode(entry.value.last.properties ?? '{}'),
    )).toList()
      ..sort((a, b) => b.count.compareTo(a.count));

    return summaries.take(limit).toList();
  }
}

@freezed
class ErrorSummary with _$ErrorSummary {
  const factory ErrorSummary({
    required String errorType,
    required int count,
    required DateTime lastOccurred,
    required Map<String, dynamic> sampleProperties,
  }) = _ErrorSummary;
}
```

### 8.2 Crash Reporting (Optional – Firebase Crashlytics)

```dart
/// If user opts in to anonymous crash reporting (future feature)
class CrashReporter {
  static bool _enabled = false;

  static Future<void> initialize({bool userConsented = false}) async {
    _enabled = userConsented;
    if (!_enabled) return;

    // Firebase Crashlytics (opt-in only)
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);
  }

  static void reportNonFatal(dynamic exception, StackTrace stack) {
    if (!_enabled) return;
    FirebaseCrashlytics.instance.recordError(exception, stack, fatal: false);
  }

  // NEVER include: file names, user data, document content
  static void setContext(String key, String value) {
    if (!_enabled) return;
    // Only safe context: device_tier, app_version, screen_name
    final safeKeys = {'device_tier', 'app_version', 'current_screen'};
    if (safeKeys.contains(key)) {
      FirebaseCrashlytics.instance.setCustomKey(key, value);
    }
  }
}
```

---

## 9. PERFORMANCE METRICS COLLECTION

### 9.1 Automatic Performance Logging

```dart
/// Mixin for timing any operation and logging to analytics
mixin PerformanceTracker {
  Future<T> trackOperation<T>(
    String operationName,
    Future<T> Function() operation,
    AnalyticsService analytics, {
    Map<String, dynamic>? extraProperties,
  }) async {
    final sw = Stopwatch()..start();
    try {
      final result = await operation();
      sw.stop();

      analytics.log(AnalyticsEvent(
        name: 'perf_$operationName',
        properties: {
          'duration_ms': sw.elapsedMilliseconds,
          'success': true,
          ...?extraProperties,
        },
      ));

      return result;
    } catch (e) {
      sw.stop();
      analytics.log(AnalyticsEvent(
        name: 'perf_$operationName',
        properties: {
          'duration_ms': sw.elapsedMilliseconds,
          'success': false,
          'error': e.runtimeType.toString(),
          ...?extraProperties,
        },
      ));
      rethrow;
    }
  }
}
```

### 9.2 Performance Alerts (Dev Dashboard)

| **Metric** | **Warning** | **Alert** | **Source Event** |
|---|---|---|---|
| Cold start | > 3s on budget device | > 5s | `perf_cold_start` |
| PDF open | > 2s for 10pg | > 5s | `perf_pdf_open` |
| Tool operation | > 10s for merge 5 files | > 30s | `perf_tool_duration` |
| DB query | > 100ms | > 500ms | `perf_db_query` |
| Jank P95 | > 20ms | > 33ms | `perf_frame_jank` |

---

## 10. REVENUE ANALYTICS

### 10.1 Revenue Events Summary

| **Metric** | **Derived From** | **Calculation** |
|---|---|---|
| Gate impression rate | `premium_gate_shown` / total tool uses | % of tool uses hitting limit |
| Ad completion rate | `premium_ad_watch_complete` / `premium_ad_watch_start` | % of started ads completed |
| Paywall conversion | `premium_purchase_complete` / `premium_gate_shown` | % of gate views → purchase |
| Revenue per user (est.) | purchases + ad views | Local estimate |
| Avg operations before gate | Count tool events before first gate | When users hit limits |

### 10.2 Revenue Dashboard Queries

```dart
@riverpod
Future<RevenueMetrics> revenueMetrics(RevenueMetricsRef ref) async {
  final dao = ref.read(analyticsDaoProvider);
  final thirtyDays = DateTime.now().subtract(const Duration(days: 30));

  final gateShown = await dao.countEvents('premium_gate_shown', since: thirtyDays);
  final adStarts = await dao.countEvents('premium_ad_watch_start', since: thirtyDays);
  final adComplete = await dao.countEvents('premium_ad_watch_complete', since: thirtyDays);
  final purchaseStart = await dao.countEvents('premium_purchase_start', since: thirtyDays);
  final purchaseComplete = await dao.countEvents('premium_purchase_complete', since: thirtyDays);

  return RevenueMetrics(
    gateImpressions: gateShown,
    adCompletionRate: adStarts > 0 ? (adComplete / adStarts * 100) : 0,
    paywallConversionRate: gateShown > 0 ? (purchaseComplete / gateShown * 100) : 0,
    purchasesCompleted: purchaseComplete,
    purchasesFailed: purchaseStart - purchaseComplete,
  );
}
```

---

## 11. PRIVACY COMPLIANCE

### 11.1 Data Handling Rules

| **Rule** | **Implementation** | **Verification** |
|---|---|---|
| No PII in events | Never log file names, paths, search queries | Code review checklist |
| No device identifiers | No GAID, IMEI, Android ID | Grep for prohibited APIs |
| Local storage only | No network calls from AnalyticsService | No http/dio imports |
| Auto-cleanup | Delete events > 90 days | Scheduled cleanup task |
| User can delete | "Clear all data" deletes analytics too | Settings action |
| No cross-session fingerprinting | Session IDs are timestamp-based, not device-based | Implementation review |

### 11.2 Data Retention

```dart
/// Cleanup old analytics entries (run monthly)
class AnalyticsCleanup {
  static Future<void> run(AppDatabase db) async {
    final cutoff = DateTime.now().subtract(const Duration(days: 90));
    await db.analyticsDao.deleteOlderThan(cutoff);
  }
}
```

### 11.3 Play Store Data Safety Answers

| **Question** | **Answer** |
|---|---|
| Does your app collect analytics data? | No (local only, never transmitted) |
| Does your app collect crash reports? | No (unless user opts in – future feature) |
| Can users request their data? | Yes – export via Settings |
| Can users delete their data? | Yes – Clear All Data in Settings |

---

## 12. ANALYTICS WORKFLOW DIAGRAMS

### 12.1 Event Flow Architecture

```mermaid
graph TD
    subgraph UI["🖥️ UI Layer"]
        ACTION["User taps<br/>Merge button"]
    end

    subgraph Provider["🔄 Provider"]
        MERGE["MergeToolProvider<br/>.merge()"]
    end

    subgraph Analytics["📊 Analytics"]
        LOG_START["log('tool_merge_start')"]
        LOG_COMPLETE["log('tool_merge_complete')"]
        LOG_FAIL["log('tool_merge_fail')"]
    end

    subgraph Storage["💾 Local Storage"]
        DB["Drift DB<br/>analytics_entries"]
        DASHBOARD["Dev Dashboard<br/>(Settings → 7× tap)"]
    end

    ACTION --> MERGE
    MERGE --> LOG_START
    MERGE -->|success| LOG_COMPLETE
    MERGE -->|failure| LOG_FAIL
    
    LOG_START & LOG_COMPLETE & LOG_FAIL --> DB
    DB --> DASHBOARD

    style DB fill:#E8F5E9,stroke:#2E7D32
    style DASHBOARD fill:#E3F2FD,stroke:#1565C0
```

### 12.2 Premium Conversion Funnel

```mermaid
graph TD
    USERS["All Users<br/>100%"] --> TOOL["Use a tool<br/>80%"]
    TOOL --> LIMIT["Hit daily limit<br/>30%"]
    LIMIT --> GATE["See premium gate<br/>30%"]
    
    GATE --> AD["Watch rewarded ad<br/>12%"]
    GATE --> PAYWALL["View paywall<br/>9%"]
    GATE --> DISMISS["Dismiss<br/>9%"]
    
    AD --> BONUS["Get +1 operation<br/>12%"]
    
    PAYWALL --> SUBSCRIBE["Tap subscribe<br/>4.5%"]
    SUBSCRIBE --> PURCHASE["Complete purchase<br/>1.5%"]
    
    PURCHASE --> RETAINED["Retained at D30<br/>1.0%"]

    style USERS fill:#E3F2FD,stroke:#1565C0
    style PURCHASE fill:#C8E6C9,stroke:#2E7D32
    style DISMISS fill:#FFF9C4,stroke:#F57F17
```

### 12.3 Data Lifecycle

```mermaid
graph LR
    EVENT["Event<br/>generated"] --> STORE["Stored in<br/>Drift DB"]
    STORE --> QUERY["Queried by<br/>dev dashboard"]
    STORE --> AGE{"Age > 90<br/>days?"}
    AGE -->|Yes| DELETE["Auto-deleted<br/>by cleanup"]
    AGE -->|No| KEEP["Retained"]
    
    STORE --> USER_DELETE["User taps<br/>'Clear All Data'"]
    USER_DELETE --> WIPE["All events<br/>deleted"]

    style DELETE fill:#FFCDD2,stroke:#B71C1C
    style WIPE fill:#FFCDD2,stroke:#B71C1C
    style KEEP fill:#C8E6C9,stroke:#2E7D32
```

### 12.4 Dev Dashboard Access

```mermaid
graph TD
    SETTINGS["Settings screen"] --> ABOUT["About section"]
    ABOUT --> TAP["Tap version<br/>number 7 times"]
    TAP --> UNLOCK["'Developer mode<br/>enabled' toast"]
    UNLOCK --> MENU["New menu item:<br/>'Analytics Dashboard'"]
    MENU --> DASH["📊 Dashboard:<br/>• Sessions<br/>• Tool usage<br/>• Top errors<br/>• Premium metrics<br/>• Performance stats"]
    
    style DASH fill:#E3F2FD,stroke:#1565C0
    style UNLOCK fill:#FFF9C4,stroke:#F57F17
```
