# 📊 PDF PRO Editor – Performance Benchmark Specification
## Complete Measurement, Baselines & Regression Framework – Extended Edition

**Version:** 7.1.0 | **Last Updated:** March 2026  
**Context:** Offline-first Flutter app | Impeller renderer | Budget to flagship Android  
**Source:** Synthesized from enhanced PRD (targets), TAD (architecture), PERF_optimization (strategies), TSD (testing), and CI/CD (automation)

---

## 📋 TABLE OF CONTENTS
1. [Benchmark Philosophy](#1-benchmark-philosophy)
2. [Device Test Matrix](#2-device-test-matrix)
3. [Startup Benchmarks](#3-startup-benchmarks)
4. [Rendering & Frame Benchmarks](#4-rendering--frame-benchmarks)
5. [PDF Operation Benchmarks](#5-pdf-operation-benchmarks)
6. [Memory Benchmarks](#6-memory-benchmarks)
7. [Storage & I/O Benchmarks](#7-storage--io-benchmarks)
8. [Battery & Thermal Benchmarks](#8-battery--thermal-benchmarks)
9. [APK Size Benchmarks](#9-apk-size-benchmarks)
10. [Benchmark Implementation (Dart Code)](#10-benchmark-implementation-dart-code)
11. [CI Benchmark Automation](#11-ci-benchmark-automation)
12. [Regression Detection & Alerting](#12-regression-detection--alerting)
13. [Competitive Benchmarking](#13-competitive-benchmarking)
14. [Benchmark Workflow Diagrams](#14-benchmark-workflow-diagrams)

---

## 1. BENCHMARK PHILOSOPHY

### 1.1 Core Principles

| **Principle** | **Rule** | **Rationale** |
|---|---|---|
| **Measure on real devices** | Physical phone, not emulator or CI runner | Emulator has different CPU/GPU/memory characteristics |
| **Measure in profile mode** | `flutter run --profile`, never debug | Debug mode is 10-50× slower due to JIT + assertions |
| **Warm up before measure** | Run operation 2× before timing | First run has cold cache penalty; measure steady-state |
| **Statistical significance** | Take P50 (median) and P95, not single run | Single measurements are noisy; outliers distort averages |
| **Reproducible conditions** | Airplane mode, no other apps, fully charged | Background apps and network affect measurements |
| **Track trends, not absolutes** | Small device differences are OK; week-over-week regression is not | Absolute numbers vary by device; trends reveal real regressions |

### 1.2 Benchmark vs Test vs Profile

| **Activity** | **Purpose** | **When** | **Automated?** |
|---|---|---|---|
| **Benchmark** | Measure performance metrics against thresholds | Pre-release, post-optimization | Semi (device-side scripts) |
| **Test** | Verify behavior correctness | Every PR | ✅ Fully (CI) |
| **Profile** | Find bottlenecks for optimization | When benchmark fails or during optimization sprints | ❌ Manual (DevTools) |

---

## 2. DEVICE TEST MATRIX

### 2.1 Reference Devices

| **Tier** | **Device** | **SoC** | **RAM** | **Android** | **Role** |
|---|---|---|---|---|---|
| 🔴 Low | Redmi 9A | Helio G25 | 2GB | 10 | Floor device – must not crash |
| 🟡 Budget | Redmi Note 10 | Snapdragon 678 | 4GB | 11 | **Primary benchmark target** (60% of users) |
| 🟢 Mid | Moto G57 Power | Snapdragon 4s Gen 2 | 4GB | 14 | Developer's device |
| 🔵 High | Samsung S24 | Snapdragon 8 Gen 3 | 8GB | 14 | Flagship ceiling |

### 2.2 Minimum Viable Performance (MVP)

| **Metric** | **🔴 Low (2GB)** | **🟡 Budget (4GB)** | **🔵 High (8GB)** |
|---|---|---|---|
| Cold start → Interactive | < 5s | **< 3s** | < 2s |
| PDF open (10 pages) | < 2s | **< 1s** | < 0.5s |
| PDF open (100 pages) | < 5s | **< 3s** | < 1.5s |
| Page turn (swipe) | < 300ms | **< 150ms** | < 80ms |
| Scroll FPS | ≥ 50fps | **≥ 57fps** | 60fps |
| Merge 5 × 10pg | < 20s | **< 10s** | < 5s |
| OCR (1 page) | < 6s | **< 3s** | < 1.5s |
| Memory (viewer) | < 120MB | **< 180MB** | < 250MB |
| App not responding (ANR) | < 1% | **< 0.5%** | < 0.1% |

### 2.3 Test PDF Corpus

| **File** | **Pages** | **Content** | **Size** | **Purpose** |
|---|---|---|---|---|
| `bench_1pg_text.pdf` | 1 | Text-only | ~50KB | Minimum operation baseline |
| `bench_10pg_mixed.pdf` | 10 | Text + images | ~2MB | Standard use case |
| `bench_50pg_text.pdf` | 50 | Text-heavy, TOC | ~1MB | Medium document |
| `bench_100pg_mixed.pdf` | 100 | Text + images + tables | ~15MB | Large document stress |
| `bench_500pg_text.pdf` | 500 | Text-only (legal doc) | ~8MB | Extreme page count |
| `bench_1pg_highres.pdf` | 1 | Single 4K image | ~12MB | Image-heavy stress |
| `bench_encrypted.pdf` | 10 | AES-256 encrypted | ~2MB | Decryption overhead |
| `bench_annotated.pdf` | 10 | 50 annotations per page | ~3MB | Annotation rendering |

---

## 3. STARTUP BENCHMARKS

### 3.1 Cold Start Measurement

| **Phase** | **Measurement Point** | **Target (4GB)** | **How to Measure** |
|---|---|---|---|
| **T0** | Process created by Android | 0ms | `adb shell am start` timestamp |
| **T1** | Native splash visible | < 200ms | Flutter native splash (before engine) |
| **T2** | Flutter engine initialized | < 900ms | `flutter run --trace-startup` → `engineEnterTimestampMicros` |
| **T3** | First frame rendered | < 1200ms | `--trace-startup` → `firstFrameRasterizedTimestampMicros` |
| **T4** | Home screen interactive | < 1500ms | Custom `PerformanceTracker.mark('home_interactive')` |
| **T5** | Recent files loaded | < 2000ms | Custom marker after DB query completes |
| **T6** | Full app ready | < 3000ms | All deferred init done (ads, file index) |

### 3.2 Warm Start Measurement

| **Scenario** | **Target (4GB)** | **How** |
|---|---|---|
| Resume from background (< 1 min) | < 200ms | `WidgetsBindingObserver.didChangeAppLifecycleState` timer |
| Resume from background (> 5 min) | < 800ms | Same + re-check file index |
| Resume + app lock | < 300ms + lock screen render | Timer from `resumed` to lock screen rendered |

### 3.3 Startup Benchmark Script

```bash
#!/bin/bash
# scripts/benchmark_startup.sh
# Run on connected device

echo "=== PDF Pro Startup Benchmark ==="
echo "Device: $(adb shell getprop ro.product.model)"
echo "Android: $(adb shell getprop ro.build.version.release)"
echo "RAM: $(adb shell cat /proc/meminfo | grep MemTotal)"
echo ""

# Kill app if running
adb shell am force-stop com.pdfpro.editor

# Clear cache for cold start
adb shell pm clear com.pdfpro.editor 2>/dev/null

# Measure cold start (5 runs)
echo "--- Cold Start (5 runs) ---"
for i in {1..5}; do
  adb shell am force-stop com.pdfpro.editor
  sleep 2
  
  START=$(date +%s%N)
  adb shell am start-activity -W com.pdfpro.editor/.MainActivity 2>&1 | grep "TotalTime"
  END=$(date +%s%N)
  
  TOTAL=$(( (END - START) / 1000000 ))
  echo "  Run $i: ${TOTAL}ms"
done

# Measure warm start (5 runs)
echo ""
echo "--- Warm Start (5 runs) ---"
for i in {1..5}; do
  adb shell input keyevent KEYCODE_HOME
  sleep 1
  
  START=$(date +%s%N)
  adb shell am start-activity -W com.pdfpro.editor/.MainActivity 2>&1 | grep "TotalTime"
  END=$(date +%s%N)
  
  TOTAL=$(( (END - START) / 1000000 ))
  echo "  Run $i: ${TOTAL}ms"
done

# Flutter trace startup
echo ""
echo "--- Flutter Trace Startup ---"
flutter run --profile --trace-startup 2>&1 | grep -E "engine|firstFrame"
```

---

## 4. RENDERING & FRAME BENCHMARKS

### 4.1 Frame Rate Metrics

| **Scenario** | **Metric** | **Target (4GB)** | **Measurement** |
|---|---|---|---|
| Home screen scroll (recent files) | P95 frame time | < 16.67ms (60fps) | DevTools Performance tab |
| File browser scroll (100 files) | P95 frame time | < 18ms (55fps min) | DevTools + `SchedulerBinding.addTimingsCallback` |
| PDF page turn (swipe) | Page transition time | < 150ms | Custom stopwatch |
| PDF pinch-to-zoom | Frame drops during gesture | < 3 dropped frames | `WidgetsBinding.drawFrame` counter |
| Thumbnail grid scroll | P95 frame time | < 18ms | DevTools |
| Editor with 20 annotations | Frame time during pan | < 16.67ms | DevTools |

### 4.2 Jank Detection System

```dart
/// Embedded jank detector – runs in profile/debug mode only
class JankDetector {
  static int _totalFrames = 0;
  static int _jankyFrames = 0;
  static final List<double> _frameTimes = [];

  static void initialize() {
    if (!kProfileMode && !kDebugMode) return;

    SchedulerBinding.instance.addTimingsCallback((timings) {
      for (final timing in timings) {
        _totalFrames++;
        final buildMs = timing.buildDuration.inMicroseconds / 1000;
        final rasterMs = timing.rasterDuration.inMicroseconds / 1000;
        final totalMs = buildMs + rasterMs;

        _frameTimes.add(totalMs);

        if (totalMs > 16.67) {
          _jankyFrames++;
          if (totalMs > 33.34) { // > 2 frames
            AppLogger.warning(
              'SEVERE JANK: ${totalMs.toStringAsFixed(1)}ms '
              '(build: ${buildMs.toStringAsFixed(1)}, '
              'raster: ${rasterMs.toStringAsFixed(1)})',
            );
          }
        }
      }
    });
  }

  static Map<String, dynamic> getReport() {
    if (_frameTimes.isEmpty) return {};
    final sorted = List<double>.from(_frameTimes)..sort();
    return {
      'total_frames': _totalFrames,
      'janky_frames': _jankyFrames,
      'jank_percentage': (_jankyFrames / _totalFrames * 100).toStringAsFixed(2),
      'p50_ms': sorted[sorted.length ~/ 2].toStringAsFixed(2),
      'p95_ms': sorted[(sorted.length * 0.95).floor()].toStringAsFixed(2),
      'p99_ms': sorted[(sorted.length * 0.99).floor()].toStringAsFixed(2),
      'max_ms': sorted.last.toStringAsFixed(2),
    };
  }

  static void reset() {
    _totalFrames = 0;
    _jankyFrames = 0;
    _frameTimes.clear();
  }
}
```

### 4.3 Rendering Benchmark Protocol

```
For each scenario:
1. Navigate to screen
2. Wait 2s (let animations settle)
3. JankDetector.reset()
4. Perform action (scroll 50 items, turn 10 pages, etc.)
5. Wait 1s (let settle)
6. JankDetector.getReport()
7. Record P50, P95, jank%
8. Repeat 3 times, take median of P95
```

---

## 5. PDF OPERATION BENCHMARKS

### 5.1 Operation Timing Matrix

| **Operation** | **Input** | **Low (2GB)** | **Budget (4GB)** | **High (8GB)** | **Unit** |
|---|---|---|---|---|---|
| Open PDF | 1 page | < 500ms | < 300ms | < 150ms | ms |
| Open PDF | 10 pages | < 2000ms | < 1000ms | < 500ms | ms |
| Open PDF | 100 pages | < 5000ms | < 3000ms | < 1500ms | ms |
| Open encrypted | 10 pages | < 3000ms | < 1500ms | < 800ms | ms |
| Render page | 1 page (A4) | < 300ms | < 150ms | < 80ms | ms |
| Search text | 50 pages | < 3000ms | < 1500ms | < 800ms | ms |
| Merge | 2 × 10pg | < 8000ms | < 4000ms | < 2000ms | ms |
| Merge | 5 × 10pg | < 20s | < 10s | < 5s | s |
| Split | 10pg → 10 files | < 5000ms | < 2500ms | < 1200ms | ms |
| Compress | 10pg mixed | < 10s | < 5s | < 3s | s |
| Image → PDF | 5 images | < 8s | < 4s | < 2s | s |
| PDF → Image | 5 pages | < 6s | < 3s | < 1.5s | s |
| OCR | 1 page | < 6s | < 3s | < 1.5s | s |
| Add password | 10pg | < 3s | < 1.5s | < 800ms | s |
| Add annotation | 1 highlight | < 100ms | < 50ms | < 30ms | ms |
| Save with annotations | 10pg, 20 annots | < 5s | < 2.5s | < 1.2s | s |

### 5.2 Benchmark Runner (Dart)

```dart
/// Runs all PDF operation benchmarks and outputs results
class PdfBenchmarkSuite {
  final IPdfEngine _engine;
  final IFileService _fileService;

  Future<BenchmarkReport> runAll() async {
    final report = BenchmarkReport();

    // Open benchmarks
    report.add(await _benchmark('open_1pg', () async {
      final doc = await _engine.open('bench_1pg_text.pdf');
      doc.dispose();
    }));

    report.add(await _benchmark('open_10pg', () async {
      final doc = await _engine.open('bench_10pg_mixed.pdf');
      doc.dispose();
    }));

    report.add(await _benchmark('open_100pg', () async {
      final doc = await _engine.open('bench_100pg_mixed.pdf');
      doc.dispose();
    }));

    // Merge benchmark
    report.add(await _benchmark('merge_5x10pg', () async {
      await _engine.merge([
        'bench_10pg_mixed.pdf', 'bench_10pg_mixed.pdf',
        'bench_10pg_mixed.pdf', 'bench_10pg_mixed.pdf',
        'bench_10pg_mixed.pdf',
      ], outputPath: '/tmp/bench_merged.pdf');
    }));

    // Compress benchmark
    report.add(await _benchmark('compress_10pg', () async {
      await _engine.compress(
        'bench_10pg_mixed.pdf',
        outputPath: '/tmp/bench_compressed.pdf',
        quality: CompressionQuality.balanced,
      );
    }));

    return report;
  }

  Future<BenchmarkResult> _benchmark(
    String name,
    Future<void> Function() operation, {
    int warmupRuns = 2,
    int measuredRuns = 5,
  }) async {
    // Warmup (discard results)
    for (var i = 0; i < warmupRuns; i++) {
      await operation();
    }

    // Measured runs
    final durations = <int>[];
    for (var i = 0; i < measuredRuns; i++) {
      final sw = Stopwatch()..start();
      await operation();
      sw.stop();
      durations.add(sw.elapsedMilliseconds);
    }

    durations.sort();
    return BenchmarkResult(
      name: name,
      runs: measuredRuns,
      p50Ms: durations[durations.length ~/ 2],
      p95Ms: durations[(durations.length * 0.95).floor()],
      minMs: durations.first,
      maxMs: durations.last,
    );
  }
}

class BenchmarkResult {
  final String name;
  final int runs, p50Ms, p95Ms, minMs, maxMs;
  const BenchmarkResult({
    required this.name, required this.runs, required this.p50Ms,
    required this.p95Ms, required this.minMs, required this.maxMs,
  });

  @override
  String toString() =>
    '$name: P50=${p50Ms}ms P95=${p95Ms}ms [min=$minMs, max=$maxMs] ($runs runs)';
}
```

---

## 6. MEMORY BENCHMARKS

### 6.1 Memory Measurement Points

| **Screen** | **Measure When** | **Baseline (4GB)** | **Ceiling** | **Alert** |
|---|---|---|---|---|
| App idle (home) | 5s after home renders | 45 MB | 80 MB | > 60 MB |
| File browser (100 files) | After list renders | 60 MB | 100 MB | > 80 MB |
| PDF viewer (10 pages) | After page 5 renders | 90 MB | 180 MB | > 150 MB |
| PDF viewer (100 pages) | After page 50 renders | 110 MB | 200 MB | > 170 MB |
| Editor (10pg, 20 annots) | After annotation drawn | 130 MB | 220 MB | > 190 MB |
| Scanner (camera preview) | Camera preview active | 80 MB | 150 MB | > 120 MB |
| During merge (5 × 10pg) | Peak of isolate | 100 MB | 250 MB | > 200 MB |

### 6.2 Memory Leak Detection Protocol

```
Memory Leak Test Protocol:
1. Record baseline memory after home screen loads (Mbaseline)
2. Navigate: Home → File Browser → PDF Viewer → Editor → Back → Back → Back → Home
3. Wait 5 seconds for GC
4. Record memory (Mafter)
5. Repeat steps 2-4 ten times
6. Record final memory (Mfinal)

PASS: Mfinal < Mbaseline + 10MB (tolerance for caches)
FAIL: Mfinal > Mbaseline + 10MB (likely leak)
CRITICAL: Mfinal increases linearly with iteration count (definite leak)
```

### 6.3 Memory Measurement Tool

```dart
class MemoryBenchmark {
  static Map<String, int> snapshot() {
    final info = ProcessInfo.currentRss; // Resident Set Size (bytes)
    return {
      'rss_mb': info ~/ (1024 * 1024),
      'dart_heap_mb': _getDartHeapSize(),
      'image_cache_mb': _getImageCacheSize(),
    };
  }

  static int _getDartHeapSize() {
    // Use dart:developer for heap stats
    final timeline = Timeline.now;
    return ProcessInfo.currentRss ~/ (1024 * 1024); // Approximation
  }

  static int _getImageCacheSize() {
    final cache = PaintingBinding.instance.imageCache;
    return cache.currentSizeBytes ~/ (1024 * 1024);
  }

  static Future<Map<String, dynamic>> leakTest({
    required Future<void> Function() navigationCycle,
    int iterations = 10,
  }) async {
    final baseline = snapshot();
    final readings = <Map<String, int>>[];

    for (var i = 0; i < iterations; i++) {
      await navigationCycle();
      await Future.delayed(const Duration(seconds: 3)); // Allow GC
      readings.add(snapshot());
    }

    final final_ = readings.last;
    final growth = final_['rss_mb']! - baseline['rss_mb']!;
    final growthPerIteration = growth / iterations;

    return {
      'baseline_mb': baseline['rss_mb'],
      'final_mb': final_['rss_mb'],
      'total_growth_mb': growth,
      'growth_per_iteration_mb': growthPerIteration.toStringAsFixed(1),
      'verdict': growth < 10 ? 'PASS' : (growthPerIteration > 2 ? 'FAIL_LEAK' : 'WARN'),
    };
  }
}
```

---

## 7. STORAGE & I/O BENCHMARKS

### 7.1 File I/O Targets

| **Operation** | **File Size** | **Target (4GB)** | **Measurement** |
|---|---|---|---|
| Read file (sequential) | 10 MB | < 200ms | `Stopwatch` around `readAsBytes()` |
| Write file (sequential) | 10 MB | < 300ms | `Stopwatch` around `writeAsBytes(flush: true)` |
| Atomic save | 10 MB | < 500ms | write.tmp + rename + delete.bak |
| Directory listing | 500 files | < 1000ms | `Directory.list()` stream complete |
| Thumbnail lookup (cache hit) | — | < 5ms | `File.exists()` + `readAsBytes()` |
| DB query (recent 20) | — | < 30ms | Drift query execution |
| DB query (search LIKE) | 1000 records | < 80ms | Drift query with index |
| DB insert (single) | — | < 10ms | Drift insert |
| DB batch insert (50) | — | < 100ms | Drift transaction batch |

### 7.2 I/O Benchmark Script

```dart
class IoBenchmark {
  static Future<Map<String, int>> run() async {
    final results = <String, int>{};
    final tempDir = await getTemporaryDirectory();

    // Generate test data
    final testData = Uint8List(10 * 1024 * 1024); // 10 MB
    final random = Random(42);
    for (var i = 0; i < testData.length; i++) {
      testData[i] = random.nextInt(256);
    }

    // Write benchmark
    final writePath = '${tempDir.path}/bench_write.bin';
    var sw = Stopwatch()..start();
    await File(writePath).writeAsBytes(testData, flush: true);
    sw.stop();
    results['write_10mb_ms'] = sw.elapsedMilliseconds;

    // Read benchmark
    sw = Stopwatch()..start();
    await File(writePath).readAsBytes();
    sw.stop();
    results['read_10mb_ms'] = sw.elapsedMilliseconds;

    // Atomic save benchmark
    sw = Stopwatch()..start();
    final tmpPath = '$writePath.tmp';
    final bakPath = '$writePath.bak';
    await File(tmpPath).writeAsBytes(testData, flush: true);
    await File(writePath).rename(bakPath);
    await File(tmpPath).rename(writePath);
    await File(bakPath).delete();
    sw.stop();
    results['atomic_save_10mb_ms'] = sw.elapsedMilliseconds;

    // Cleanup
    await File(writePath).delete();

    return results;
  }
}
```

---

## 8. BATTERY & THERMAL BENCHMARKS

### 8.1 Battery Drain Measurement

| **Scenario** | **Duration** | **Max Drain** | **Measurement** |
|---|---|---|---|
| Idle on home screen | 30 minutes | < 2% | `adb shell dumpsys battery` before/after |
| Reading PDF (scrolling) | 30 minutes | < 4% | Same |
| Active editing | 30 minutes | < 5% | Same |
| Camera scanning | 10 minutes | < 4% | Same |
| Background (minimized) | 60 minutes | < 0.5% | Same |

### 8.2 Battery Benchmark Script

```bash
#!/bin/bash
# scripts/benchmark_battery.sh

echo "=== Battery Drain Benchmark ==="
echo "Ensure: Airplane mode ON, brightness 50%, other apps closed"
echo ""

# Record starting battery
START_LEVEL=$(adb shell dumpsys battery | grep "level:" | awk '{print $2}')
echo "Starting level: ${START_LEVEL}%"
echo "Scenario: [describe what you're doing]"
echo "Press Enter when done..."
read

# Record ending battery
END_LEVEL=$(adb shell dumpsys battery | grep "level:" | awk '{print $2}')
DRAIN=$((START_LEVEL - END_LEVEL))
echo "Ending level: ${END_LEVEL}%"
echo "Drain: ${DRAIN}%"
```

### 8.3 Thermal Monitoring

```dart
class ThermalBenchmark {
  static Future<Map<String, dynamic>> measureDuringOperation(
    String name,
    Future<void> Function() operation,
  ) async {
    // Record CPU temp before (requires root or thermal API)
    final tempBefore = await _getCpuTemperature();
    
    final sw = Stopwatch()..start();
    await operation();
    sw.stop();
    
    final tempAfter = await _getCpuTemperature();
    
    return {
      'operation': name,
      'duration_ms': sw.elapsedMilliseconds,
      'temp_before_c': tempBefore,
      'temp_after_c': tempAfter,
      'temp_rise_c': tempAfter - tempBefore,
      'thermal_alert': (tempAfter - tempBefore) > 5 ? 'WARN' : 'OK',
    };
  }

  static Future<double> _getCpuTemperature() async {
    // Read from thermal zone (Android-specific, may need shell access)
    try {
      final result = await Process.run('cat', ['/sys/class/thermal/thermal_zone0/temp']);
      return int.parse(result.stdout.toString().trim()) / 1000.0;
    } catch (_) {
      return -1; // Not available
    }
  }
}
```

---

## 9. APK SIZE BENCHMARKS

### 9.1 Size Budget Tracking

| **Component** | **Budget** | **Measurement** | **Alert If** |
|---|---|---|---|
| Total APK (fat) | 56 MB | `stat` after `flutter build apk` | > 56 MB |
| Total AAB | 40 MB | `stat` after `flutter build appbundle` | > 40 MB |
| Per-ABI APK (arm64) | 22 MB | `--split-per-abi` arm64-v8a | > 25 MB |
| Per-ABI APK (armv7) | 20 MB | `--split-per-abi` armeabi-v7a | > 23 MB |
| Play Store download (arm64) | 18 MB | Play Console size report | > 20 MB |
| Dart AOT code | 8 MB | `--analyze-size` treemap | > 10 MB |
| Assets (fonts + icons + lottie) | 4 MB | Sum of `assets/` directory | > 5 MB |
| Native libraries | 12 MB | `lib/` in APK | > 15 MB |

### 9.2 Size Tracking Script

```bash
#!/bin/bash
# scripts/benchmark_size.sh

echo "=== APK Size Benchmark ==="

# Build all variants
flutter build apk --release --dart-define=ENV=release
flutter build apk --release --dart-define=ENV=release --split-per-abi
flutter build appbundle --release --dart-define=ENV=release

# Report sizes
echo ""
echo "| Artifact | Size |"
echo "|---|---|"

for f in build/app/outputs/flutter-apk/*.apk; do
  SIZE=$(stat -c%s "$f" 2>/dev/null || stat -f%z "$f")
  SIZE_MB=$(echo "scale=2; $SIZE / 1048576" | bc)
  echo "| $(basename $f) | ${SIZE_MB} MB |"
done

for f in build/app/outputs/bundle/release/*.aab; do
  SIZE=$(stat -c%s "$f" 2>/dev/null || stat -f%z "$f")
  SIZE_MB=$(echo "scale=2; $SIZE / 1048576" | bc)
  echo "| $(basename $f) | ${SIZE_MB} MB |"
done

# Analyze size breakdown
echo ""
echo "--- Detailed Size Analysis ---"
flutter build apk --release --dart-define=ENV=release --analyze-size 2>&1 | tail -20
```

---

## 10. BENCHMARK IMPLEMENTATION (DART CODE)

### 10.1 Full Benchmark Runner

```dart
/// Complete benchmark suite entry point
/// Run via: flutter run --profile -t lib/benchmark_main.dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DeviceTierDetector.detect();

  print('╔══════════════════════════════════════╗');
  print('║   PDF Pro Performance Benchmarks     ║');
  print('║   Device: ${DeviceTierDetector.current.name.padRight(26)}║');
  print('╚══════════════════════════════════════╝');
  print('');

  final results = <String, BenchmarkResult>{};

  // 1. Startup (measured externally via --trace-startup)
  print('▶ Startup: use --trace-startup flag');

  // 2. PDF Operations
  print('▶ PDF Operations...');
  final pdfSuite = PdfBenchmarkSuite(engine: SyncfusionPdfEngine());
  final pdfReport = await pdfSuite.runAll();
  for (final r in pdfReport.results) {
    results[r.name] = r;
    print('  ${r}');
  }

  // 3. I/O
  print('▶ Storage I/O...');
  final ioResults = await IoBenchmark.run();
  ioResults.forEach((k, v) => print('  $k: ${v}ms'));

  // 4. Memory snapshot
  print('▶ Memory...');
  final mem = MemoryBenchmark.snapshot();
  mem.forEach((k, v) => print('  $k: ${v} MB'));

  // 5. Frame jank (requires UI interaction – skip in headless)
  print('▶ Frame jank: use DevTools Performance tab');

  // Summary
  print('');
  print('═══════════ SUMMARY ═══════════');
  print('');

  // Check against thresholds
  final thresholds = {
    'open_1pg': 300, 'open_10pg': 1000, 'open_100pg': 3000,
    'merge_5x10pg': 10000, 'compress_10pg': 5000,
  };

  var allPass = true;
  for (final entry in thresholds.entries) {
    final result = results[entry.key];
    if (result != null) {
      final status = result.p95Ms <= entry.value ? '✅ PASS' : '❌ FAIL';
      if (result.p95Ms > entry.value) allPass = false;
      print('  ${entry.key}: P95=${result.p95Ms}ms (target: ≤${entry.value}ms) $status');
    }
  }

  print('');
  print(allPass ? '🎉 ALL BENCHMARKS PASSED' : '⚠️ SOME BENCHMARKS FAILED');

  exit(allPass ? 0 : 1);
}
```

### 10.2 Benchmark Report Format (JSON)

```json
{
  "timestamp": "2026-03-09T09:45:00Z",
  "device": {
    "model": "Moto G57 Power",
    "soc": "Snapdragon 4s Gen 2",
    "ram_gb": 4,
    "android_version": 14,
    "tier": "medium"
  },
  "app": {
    "version": "1.0.0+1",
    "flutter_version": "3.24.0",
    "build_mode": "profile"
  },
  "results": {
    "startup": { "cold_ms": 2450, "warm_ms": 380 },
    "pdf_open": {
      "1pg": { "p50_ms": 180, "p95_ms": 250 },
      "10pg": { "p50_ms": 650, "p95_ms": 920 },
      "100pg": { "p50_ms": 2100, "p95_ms": 2800 }
    },
    "pdf_merge_5x10": { "p50_ms": 7200, "p95_ms": 8900 },
    "pdf_compress_10pg": { "p50_ms": 3800, "p95_ms": 4600 },
    "io": {
      "read_10mb_ms": 120, "write_10mb_ms": 210,
      "atomic_save_10mb_ms": 380
    },
    "memory": {
      "home_mb": 48, "viewer_10pg_mb": 95,
      "editor_mb": 125, "peak_merge_mb": 180
    },
    "apk_size": {
      "fat_apk_mb": 42.3, "arm64_apk_mb": 21.1,
      "aab_mb": 35.8
    },
    "frame_jank": {
      "home_scroll_p95_ms": 12.4,
      "viewer_scroll_p95_ms": 14.8,
      "jank_percentage": 1.2
    }
  },
  "verdict": "PASS"
}
```

---

## 11. CI BENCHMARK AUTOMATION

### 11.1 Size Benchmark in CI (Automated)

```yaml
# .github/workflows/benchmark.yml
name: Size Benchmark

on:
  push:
    branches: [main]
  pull_request:
    branches: [main]

jobs:
  size-check:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with: { flutter-version: '3.24.0' }
      - uses: actions/setup-java@v4
        with: { distribution: 'temurin', java-version: '17' }

      - run: flutter pub get
      - run: flutter build apk --release --split-per-abi --dart-define=ENV=release

      - name: Check APK sizes
        run: |
          echo "### 📦 APK Size Report" >> $GITHUB_STEP_SUMMARY
          echo "| Variant | Size | Budget | Status |" >> $GITHUB_STEP_SUMMARY
          echo "|---|---|---|---|" >> $GITHUB_STEP_SUMMARY

          for f in build/app/outputs/flutter-apk/*-release.apk; do
            SIZE=$(stat -c%s "$f")
            SIZE_MB=$(echo "scale=2; $SIZE / 1048576" | bc)
            NAME=$(basename $f)

            if [[ "$NAME" == *"arm64"* ]]; then
              BUDGET=25
            elif [[ "$NAME" == *"armeabi"* ]]; then
              BUDGET=23
            else
              BUDGET=56
            fi

            if (( $(echo "$SIZE_MB > $BUDGET" | bc -l) )); then
              STATUS="❌ OVER"
              echo "::error::$NAME is ${SIZE_MB}MB, exceeds ${BUDGET}MB budget"
            else
              STATUS="✅ OK"
            fi

            echo "| $NAME | ${SIZE_MB} MB | ${BUDGET} MB | $STATUS |" >> $GITHUB_STEP_SUMMARY
          done
```

### 11.2 Benchmark History Tracking

```bash
# Store benchmark results as JSON in a dedicated branch
# .github/workflows/benchmark.yml (additional step)

      - name: Save benchmark to history
        if: github.ref == 'refs/heads/main'
        run: |
          mkdir -p benchmarks/
          cp benchmark_report.json "benchmarks/$(date +%Y%m%d_%H%M%S).json"
          # Commit to benchmark-data branch
          git checkout -b benchmark-data || git checkout benchmark-data
          git add benchmarks/
          git commit -m "benchmark: $(date +%Y-%m-%d)"
          git push origin benchmark-data
```

---

## 12. REGRESSION DETECTION & ALERTING

### 12.1 Regression Thresholds

| **Metric** | **Warning (vs baseline)** | **Failure** | **Action** |
|---|---|---|---|
| Startup time | > 10% slower | > 25% slower | Block release |
| PDF open | > 15% slower | > 30% slower | Investigate |
| Merge/split/compress | > 20% slower | > 40% slower | Investigate |
| Memory usage | > 15% higher | > 30% higher | Profile for leak |
| APK size | > 2 MB increase | > 5 MB increase | Block release |
| Frame jank P95 | > 2ms higher | > 4ms higher | Profile rendering |
| Scroll jank % | > 2% higher | > 5% higher | Block release |

### 12.2 Regression Report Template

```markdown
## 🔴 Performance Regression Detected

**Commit:** abc1234 ("feat: add watermark tool")
**Metric:** PDF open (100 pages)
**Baseline:** P95 = 2800ms
**Current:** P95 = 3900ms (+39%)
**Threshold:** +30% = FAILURE

### Analysis
- Watermark tool pre-loads all page images on open
- Should only load watermarks when watermark tool is selected

### Fix Required
- Move watermark page scan to `WatermarkProvider.build()`, not `PdfDocument.build()`
- Expected fix: P95 back to ~2800ms

### Validation
- [ ] Fix applied
- [ ] Re-run benchmark
- [ ] P95 within baseline ±15%
```

---

## 13. COMPETITIVE BENCHMARKING

### 13.1 Competitor Comparison Target

| **Metric** | **PDF Pro (Target)** | **Adobe Reader** | **Xodo** | **iLovePDF** |
|---|---|---|---|---|
| APK download size | < 20 MB | ~70 MB | ~35 MB | ~25 MB |
| Cold start | < 3s | ~4s | ~3s | ~3s |
| Open 10pg PDF | < 1s | ~1.5s | ~1s | ~1.5s |
| Memory (viewer) | < 180 MB | ~250 MB | ~200 MB | ~180 MB |
| Offline capability | ✅ 100% | ❌ Partial | ✅ Mostly | ❌ Partial |
| Privacy | ✅ Zero data | ❌ Telemetry | ⚠️ Some | ❌ Cloud |

### 13.2 Our Competitive Advantages

| **Advantage** | **Why It Matters** |
|---|---|
| Smallest APK (< 20MB download) | Users in India/SEA have limited storage |
| Fastest cold start | First impression; fewer uninstalls |
| Lowest memory usage | Works on 2-3GB devices competitors can't |
| 100% offline | No buffering, no server dependency |
| Zero data collection | Trust differentiator in privacy-conscious market |

---

## 14. BENCHMARK WORKFLOW DIAGRAMS

### 14.1 Complete Benchmark Pipeline

```mermaid
graph TD
    subgraph Automated["🤖 Automated (CI)"]
        PR["PR Created"] --> SIZE["APK Size Check"]
        SIZE --> PASS_SIZE{"< Budget?"}
        PASS_SIZE -->|Yes| MERGE_OK["✅ Size OK"]
        PASS_SIZE -->|No| BLOCK["❌ Block PR"]
    end

    subgraph SemiAuto["⚡ Semi-Automated (Device)"]
        RELEASE["Pre-Release"] --> STARTUP["Startup Benchmark<br/>5 cold + 5 warm"]
        STARTUP --> PDF_OPS["PDF Operation Suite<br/>8 benchmarks × 5 runs"]
        PDF_OPS --> MEMORY["Memory Leak Test<br/>10 navigation cycles"]
        MEMORY --> IO["I/O Benchmark<br/>read + write + atomic"]
    end

    subgraph Manual["👁️ Manual (Quarterly)"]
        QUARTERLY["Quarterly Review"] --> BATTERY["Battery Drain<br/>30min scenarios"]
        BATTERY --> THERMAL["Thermal Check<br/>sustained operations"]
        THERMAL --> COMPETE["Competitive Benchmark<br/>vs Adobe, Xodo"]
    end

    subgraph Analysis["📊 Analysis"]
        MERGE_OK & PDF_OPS & MEMORY & IO --> REPORT["Generate JSON Report"]
        REPORT --> COMPARE["Compare vs Baseline"]
        COMPARE --> REGRESS{"Regression<br/>detected?"}
        REGRESS -->|No| SHIP["✅ Ship"]
        REGRESS -->|Yes| INVESTIGATE["🔍 Profile with DevTools"]
        INVESTIGATE --> FIX["Fix → Re-benchmark"]
        FIX --> COMPARE
    end

    style BLOCK fill:#FFCDD2,stroke:#B71C1C
    style SHIP fill:#C8E6C9,stroke:#2E7D32
```

### 14.2 Benchmark Decision Tree

```mermaid
graph TD
    CHANGE["Code Change"] --> TYPE{"What changed?"}
    
    TYPE -->|"New dependency"| SIZE_CHECK["Run APK size benchmark"]
    TYPE -->|"PDF engine code"| OP_CHECK["Run PDF operation suite"]
    TYPE -->|"UI/widget code"| FRAME_CHECK["Run frame jank check"]
    TYPE -->|"State/provider"| MEM_CHECK["Run memory leak test"]
    TYPE -->|"New feature"| ALL_CHECK["Run full benchmark suite"]
    
    SIZE_CHECK & OP_CHECK & FRAME_CHECK & MEM_CHECK & ALL_CHECK --> COMPARE{"vs Baseline"}
    
    COMPARE -->|"Within threshold"| PASS["✅ Proceed"]
    COMPARE -->|"Warning zone"| NOTE["⚠️ Note in PR, proceed"]
    COMPARE -->|"Failure zone"| MUST_FIX["❌ Must fix before merge"]
    
    style PASS fill:#C8E6C9,stroke:#2E7D32
    style NOTE fill:#FFF9C4,stroke:#F57F17
    style MUST_FIX fill:#FFCDD2,stroke:#B71C1C
```

### 14.3 Memory Leak Detection Flow

```mermaid
graph TD
    START["Record baseline<br/>memory (M0)"] --> CYCLE["Navigate:<br/>Home → Browser →<br/>Viewer → Editor →<br/>Back × 3 → Home"]
    CYCLE --> GC["Wait 5s for GC"]
    GC --> RECORD["Record memory (Mi)"]
    RECORD --> COUNT{"Iteration<br/>< 10?"}
    COUNT -->|Yes| CYCLE
    COUNT -->|No| ANALYZE["Analyze trend"]
    
    ANALYZE --> FLAT{"Memory<br/>growth < 10MB<br/>total?"}
    FLAT -->|Yes| PASS["✅ PASS<br/>No leak detected"]
    FLAT -->|No| LINEAR{"Linear<br/>growth?"}
    LINEAR -->|Yes| FAIL["❌ FAIL<br/>Definite memory leak"]
    LINEAR -->|No| WARN["⚠️ WARN<br/>Cache growth, investigate"]
    
    FAIL --> DEVTOOLS["Open DevTools<br/>Memory tab"]
    DEVTOOLS --> IDENTIFY["Identify retained<br/>objects"]
    IDENTIFY --> FIX["Fix: add dispose(),<br/>ref.onDispose(),<br/>or cache eviction"]
    
    style PASS fill:#C8E6C9,stroke:#2E7D32
    style FAIL fill:#FFCDD2,stroke:#B71C1C
    style WARN fill:#FFF9C4,stroke:#F57F17
```

### 14.4 Benchmark History Trend

```mermaid
graph LR
    subgraph Timeline["Benchmark Trend (Monthly)"]
        V10["v1.0.0<br/>P95: 2800ms<br/>APK: 42MB<br/>Mem: 95MB"]
        V11["v1.1.0<br/>P95: 2600ms ✅<br/>APK: 43MB ✅<br/>Mem: 92MB ✅"]
        V12["v1.2.0<br/>P95: 3900ms ❌<br/>APK: 48MB ⚠️<br/>Mem: 130MB ❌"]
        V12F["v1.2.1 (fix)<br/>P95: 2700ms ✅<br/>APK: 44MB ✅<br/>Mem: 98MB ✅"]
    end

    V10 --> V11 --> V12 --> V12F

    style V10 fill:#C8E6C9,stroke:#2E7D32
    style V11 fill:#C8E6C9,stroke:#2E7D32
    style V12 fill:#FFCDD2,stroke:#B71C1C
    style V12F fill:#C8E6C9,stroke:#2E7D32
```
