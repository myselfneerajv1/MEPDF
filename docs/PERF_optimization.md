# ⚡ PDF PRO Editor – Performance Optimization Specification
## Complete Performance Architecture – Extended Edition

**Version:** 7.1.0 | **Last Updated:** March 2026  
**Context:** Offline-first Flutter app | Impeller renderer | Target: Budget to flagship Android  
**Source:** Synthesized from enhanced PRD, TAD, UI/UX, and error handling documents

---

## 📋 TABLE OF CONTENTS
1. [Performance Philosophy & Targets](#1-performance-philosophy--targets)
2. [Device Tier Adaptive System](#2-device-tier-adaptive-system)
3. [Startup Optimization](#3-startup-optimization)
4. [Rendering & Frame Rate](#4-rendering--frame-rate)
5. [Memory Management](#5-memory-management)
6. [PDF Engine Optimization](#6-pdf-engine-optimization)
7. [Isolate & Concurrency](#7-isolate--concurrency)
8. [Storage & I/O Optimization](#8-storage--io-optimization)
9. [Image & Thumbnail Pipeline](#9-image--thumbnail-pipeline)
10. [Animation & UI Performance](#10-animation--ui-performance)
11. [Battery & Thermal Management](#11-battery--thermal-management)
12. [APK Size Optimization](#12-apk-size-optimization)
13. [Performance Monitoring & Profiling](#13-performance-monitoring--profiling)
14. [Performance Workflow Diagrams](#14-performance-workflow-diagrams)

---

## 1. PERFORMANCE PHILOSOPHY & TARGETS

### 1.1 Core Principles

| **Principle** | **Rule** | **Why** |
|---|---|---|
| **Budget-first design** | Optimize for Redmi Note 10 (4GB RAM, Snapdragon 678) first | 60%+ of target market uses budget phones |
| **Lazy everything** | Don't load what the user can't see | Memory is precious on 3-4GB devices |
| **Measure before optimize** | Profile with DevTools before any optimization | Intuition-based optimization often makes things worse |
| **Degrade gracefully** | Reduce visual fidelity on low-end, never reduce functionality | User keeps all features, just fewer animations |
| **No jank tolerance** | 60fps minimum, 16.67ms per frame budget | Any dropped frame feels "laggy" to users |

### 1.2 Performance Targets by Device Tier

| **Metric** | **Low (≤3GB)** | **Medium (4-6GB)** | **High (≥8GB)** | **How Measured** |
|---|---|---|---|---|
| Cold start | < 4s | < 3s | < 2.5s | `flutter run --trace-startup` |
| Warm start | < 1.5s | < 1s | < 0.8s | App lifecycle resume |
| Page render (PDF) | < 500ms | < 300ms | < 200ms | Custom stopwatch |
| Page turn (slide) | < 200ms | < 150ms | < 100ms | Frame timing |
| Merge 5 PDFs (10pg ea) | < 15s | < 8s | < 5s | Isolate timer |
| OCR 1 page | < 4s | < 2.5s | < 1.5s | ML Kit callback |
| Scroll FPS | ≥ 55fps | ≥ 58fps | 60fps | DevTools perf overlay |
| Memory (home) | < 60MB | < 80MB | < 100MB | `dart:developer` |
| Memory (viewer) | < 120MB | < 180MB | < 250MB | `dart:developer` |
| ANR rate | < 0.5% | < 0.3% | < 0.1% | Play Console vitals |

---

## 2. DEVICE TIER ADAPTIVE SYSTEM

### 2.1 Tier Detection

```dart
enum DeviceTier { low, medium, high }

class DeviceTierDetector {
  static late DeviceTier current;
  
  static Future<void> detect() async {
    final info = await DeviceInfoPlugin().androidInfo;
    final totalRam = info.totalMemory ?? 0; // bytes
    final ramGB = totalRam / (1024 * 1024 * 1024);
    
    if (ramGB <= 3) {
      current = DeviceTier.low;
    } else if (ramGB <= 6) {
      current = DeviceTier.medium;
    } else {
      current = DeviceTier.high;
    }
  }
}
```

### 2.2 Adaptive Feature Matrix

| **Feature** | **Low Tier** | **Medium Tier** | **High Tier** |
|---|---|---|---|
| **Glassmorphism** | ❌ Solid backgrounds | ✅ Blur 8px | ✅ Blur 16px |
| **Page cache** | Current ±0 (1 page) | Current ±1 (3 pages) | Current ±2 (5 pages) |
| **Thumbnail grid** | 4 visible, lazy | 8 visible, lazy | 12 visible, preload |
| **LRU cache** | 15 MB | 30 MB | 50 MB |
| **Isolate pool** | 1 worker | 2 workers | 2 workers |
| **Animation duration** | 0.5× speed (faster) | 1× | 1× |
| **Skeleton shimmer** | Static placeholder | Animated shimmer | Animated shimmer |
| **Image quality** | 1024px max | 2048px max | Original resolution |
| **Lottie animations** | ❌ Static fallback | ✅ Simplified | ✅ Full quality |
| **Shadow rendering** | ❌ Borders only | ✅ Simple shadow | ✅ Full shadow |
| **File thumbnails** | 60×80 | 100×130 | 150×195 |

### 2.3 Adaptive Config Provider

```dart
@riverpod
AdaptiveConfig adaptiveConfig(Ref ref) {
  return switch (DeviceTierDetector.current) {
    DeviceTier.low => const AdaptiveConfig(
      maxLruCacheMB: 15,
      pageWindowRadius: 0,
      thumbnailSize: Size(60, 80),
      maxIsolates: 1,
      enableGlass: false,
      enableLottie: false,
      imageMaxDimension: 1024,
      animationScale: 0.5,
    ),
    DeviceTier.medium => const AdaptiveConfig(
      maxLruCacheMB: 30,
      pageWindowRadius: 1,
      thumbnailSize: Size(100, 130),
      maxIsolates: 2,
      enableGlass: true,
      enableLottie: true,
      imageMaxDimension: 2048,
      animationScale: 1.0,
    ),
    DeviceTier.high => const AdaptiveConfig(
      maxLruCacheMB: 50,
      pageWindowRadius: 2,
      thumbnailSize: Size(150, 195),
      maxIsolates: 2,
      enableGlass: true,
      enableLottie: true,
      imageMaxDimension: 4096,
      animationScale: 1.0,
    ),
  };
}
```

---

## 3. STARTUP OPTIMIZATION

### 3.1 Current Bottlenecks (from TAD analysis)

| **Operation** | **Duration** | **Blocking?** | **Optimization** |
|---|---|---|---|
| Native splash render | ~200ms | ✅ Yes (good) | Flutter native splash – zero code overhead |
| Flutter engine init | ~600-800ms | ✅ Yes (unavoidable) | Keep `main()` minimal, defer everything possible |
| Database open (Drift) | ~200-300ms | ✅ Yes | Open with `LazyDatabase`, schema migration cached |
| Settings load (Hive) | ~100-200ms | ✅ Yes | Use Hive – fast binary KV store |
| Theme application | ~50ms | ✅ Yes | Pre-computed `ThemeData`, not built on every launch |
| Ad SDK init | ~500ms | ❌ No | Defer to `addPostFrameCallback` |
| File indexing | ~1-3s | ❌ No | Background task after first frame |
| Camera init | ~500ms | ❌ No | On-demand only |
| OCR model | ~2-5s | ❌ No | Download on first OCR use, not at startup |

### 3.2 Optimized main() Sequence

```dart
void main() async {
  // ─── CRITICAL PATH (blocking, before first frame) ───
  WidgetsFlutterBinding.ensureInitialized();
  
  // Parallel init of independent services
  await Future.wait([
    DeviceTierDetector.detect(),        // ~50ms
    AppDatabase.initialize(),            // ~200ms
    HiveService.initialize(),            // ~100ms
  ]);
  
  final settings = await SettingsService.load();  // ~50ms (from Hive)
  
  // ─── FIRST FRAME RENDER ─── (~1.1s total to here)
  runApp(
    ProviderScope(
      overrides: [settingsProvider.overrideWithValue(settings)],
      child: const PdfProApp(),
    ),
  );
  
  // ─── DEFERRED (non-blocking, after first frame) ───
  WidgetsBinding.instance.addPostFrameCallback((_) async {
    await Future.wait([
      AdService.initialize(),             // ~500ms
      AnalyticsService.initialize(),      // ~200ms
      CrashRecoveryService.check(),       // ~100ms
    ]);
    // Background file indexing (don't await)
    unawaited(FileIndexService.scanInBackground());
  });
}
```

### 3.3 Splash Screen Strategy

```dart
// Use flutter_native_splash – renders before Flutter engine loads
// flutter_native_splash.yaml:
flutter_native_splash:
  color: "#0D5BD9"
  image: assets/splash_logo.png
  android_12:
    color: "#0D5BD9"
    icon_background_color: "#0D5BD9"
    image: assets/splash_logo.png
```

> [!TIP]
> **Remove the custom Splash Page (UI-01).** Use only `flutter_native_splash` which renders during engine initialization – zero wasted time. Route directly to Home or Onboarding.

---

## 4. RENDERING & FRAME RATE

### 4.1 Flutter Impeller (3.24+) Considerations

| **Change from Skia** | **Impact** | **Action** |
|---|---|---|
| Shader precompilation at build time | `ShaderWarmUp` is unnecessary | **Remove any ShaderWarmUp code** |
| Better `BackdropFilter` performance | Glass effects slightly cheaper | Still limit to ≤3 per screen |
| `saveLayer` optimization | Elevation shadows cheaper | Leave platform handle shadows |
| Text rendering improvements | Smoother text at all sizes | No action needed |

### 4.2 Widget Build Optimization

| **Pattern** | **Cost** | **Optimization** |
|---|---|---|
| `setState` on large widget | Rebuilds entire subtree | Use **`Riverpod select()`** for surgical rebuilds |
| Building PDF pages in `ListView` | All pages built eagerly | Use **`ListView.builder`** (lazy) + `addAutomaticKeepAlives: false` |
| Complex tool grid | 40+ tool widgets built at once | Use **`const` constructors** for all static widgets |
| Editor canvas | Full repaint on every annotation | Wrap drawing area in **`RepaintBoundary`** |
| Thumbnail grid scrolling | Decode images during scroll | **Decode off-screen**, cache as `ui.Image` |

### 4.3 Critical Widget Patterns

```dart
// ✅ GOOD: Surgical rebuild with select
class PageCounter extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Only rebuilds when currentPage changes, not when zoom/scroll changes
    final page = ref.watch(
      pdfDocumentProvider(path).select((s) => s.valueOrNull?.currentPage),
    );
    return Text('Page $page');
  }
}

// ❌ BAD: Rebuilds on any state change
class PageCounterBad extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(pdfDocumentProvider(path)); // watches EVERYTHING
    return Text('Page ${state.valueOrNull?.currentPage}');
  }
}
```

```dart
// ✅ GOOD: RepaintBoundary for heavy painting
class EditorCanvas extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        painter: AnnotationPainter(annotations),
        child: const SizedBox.expand(),
      ),
    );
  }
}
```

### 4.4 Jank Budget per Frame

```
Total frame budget: 16.67ms (60fps)
├── Build phase:     < 4ms  (widget tree construction)
├── Layout phase:    < 3ms  (size/position calculation)
├── Paint phase:     < 4ms  (draw commands)
├── Compositing:     < 3ms  (layer composition)
└── Raster (GPU):    < 2ms  (pixel rendering)
    Remaining:       ~0.67ms margin
```

---

## 5. MEMORY MANAGEMENT

### 5.1 Memory Budget per Screen

| **Screen** | **Base** | **Peak** | **Ceiling** | **Strategy** |
|---|---|---|---|---|
| Home | 40MB | 60MB | 80MB | Lazy thumbnails, dispose on navigate away |
| File Browser | 50MB | 80MB | 100MB | Virtual scroll, 20 items max in memory |
| PDF Viewer | 80MB | 180MB | 220MB | Page windowing, dispose distant pages |
| PDF Editor | 100MB | 220MB | 280MB | Annotation streaming, flatten on save |
| Scanner | 60MB | 150MB | 200MB | Release camera preview on pause |
| Merge Tool | 50MB | 200MB | 250MB | Isolate-based, stream page by page |
| OCR | 70MB | 180MB | 220MB | Process one page at a time |

### 5.2 LRU Cache Architecture

```dart
class AdaptiveLruCache<K, V> {
  final int _maxSizeBytes;
  final LinkedHashMap<K, _CacheEntry<V>> _cache = LinkedHashMap();
  int _currentSizeBytes = 0;

  AdaptiveLruCache({required int maxSizeMB})
      : _maxSizeBytes = maxSizeMB * 1024 * 1024;

  V? get(K key) {
    final entry = _cache.remove(key);
    if (entry != null) {
      _cache[key] = entry; // Move to end (most recently used)
      return entry.value;
    }
    return null;
  }

  void put(K key, V value, int sizeBytes) {
    // Evict until we have space
    while (_currentSizeBytes + sizeBytes > _maxSizeBytes && _cache.isNotEmpty) {
      final evictedKey = _cache.keys.first;
      final evicted = _cache.remove(evictedKey)!;
      _currentSizeBytes -= evicted.sizeBytes;
      evicted.onEvict?.call(); // Dispose resources
    }

    _cache[key] = _CacheEntry(value, sizeBytes);
    _currentSizeBytes += sizeBytes;
  }

  void clear() {
    for (final entry in _cache.values) {
      entry.onEvict?.call();
    }
    _cache.clear();
    _currentSizeBytes = 0;
  }
}
```

### 5.3 Memory Pressure Response

```dart
class MemoryPressureHandler {
  static void initialize() {
    // Listen to system memory pressure signals
    SystemChannels.system.setMessageHandler((message) async {
      if (message == 'memoryPressure') {
        _handlePressure();
      }
      return null;
    });
  }

  static void _handlePressure() {
    // Stage 1: Clear non-essential caches
    ThumbnailCache.instance.clear();
    ImageCache().clear();
    
    // Stage 2: Reduce page window
    PdfPageCache.instance.reduceToCurrentOnly();
    
    // Stage 3: Force garbage collection hint
    // (Dart GC is automatic, but we can help by nullifying references)
    AppLogger.warning('Memory pressure received - caches cleared');
  }
}
```

### 5.4 Widget Disposal Best Practices

```dart
// ✅ Dispose resources in providers
@riverpod
class PdfDocument extends _$PdfDocument {
  @override
  FutureOr<PdfDocumentState> build(String filePath) async {
    // Auto-dispose: clean up when provider is no longer watched
    ref.onDispose(() {
      state.valueOrNull?.document.dispose();
      AppLogger.debug('PdfDocument disposed for: [redacted]');
    });
    // ... load document
  }
}

// ✅ Release camera on lifecycle changes
class ScannerPage extends ConsumerStatefulWidget {
  @override
  ConsumerState<ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends ConsumerState<ScannerPage>
    with WidgetsBindingObserver {
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive) {
      ref.read(cameraControllerProvider).pausePreview();
    } else if (state == AppLifecycleState.resumed) {
      ref.read(cameraControllerProvider).resumePreview();
    }
  }
}
```

---

## 6. PDF ENGINE OPTIMIZATION

### 6.1 Page Rendering Pipeline

| **Stage** | **Operation** | **Optimization** |
|---|---|---|
| 1. Load | Read file bytes from disk | Use `RandomAccessFile` for seeking, don't load entire file |
| 2. Parse | Syncfusion parses PDF structure | Cache parsed structure, re-parse only on file change |
| 3. Render | Rasterize page to bitmap | Render at screen DPI (not print DPI: 72dpi, not 300dpi) |
| 4. Display | Show in `SfPdfViewer` | Let Syncfusion handle page recycling internally |
| 5. Cache | Store rendered page bitmap | LRU cache with adaptive size per device tier |

### 6.2 Large PDF Strategy (500+ pages)

| **Approach** | **Implementation** |
|---|---|
| **Never load all pages** | Syncfusion loads pages on-demand by default |
| **Thumbnail on-demand** | Generate thumbnails only when thumbnail view is opened |
| **Search streaming** | Search page-by-page, show results as found (don't wait for all) |
| **Bookmark indexed** | Store page index in Drift, jump directly without scanning |
| **TOC cached** | Parse Table of Contents once, cache in memory |

### 6.3 Annotation Rendering

```dart
// Separate annotation layer from PDF rendering
class AnnotationOverlay extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(  // Isolated from PDF repaint
      child: CustomPaint(
        painter: AnnotationPainter(
          annotations: currentPageAnnotations,
          selectedAnnotation: selected,
        ),
        // isComplex hint for the engine
        isComplex: true,
        willChange: true, // Annotations change frequently during editing
      ),
    );
  }
}
```

---

## 7. ISOLATE & CONCURRENCY

### 7.1 Isolate Pool Rules

| **Rule** | **Rationale** |
|---|---|
| Max **1 isolate** on low-tier, **2** on medium/high | CPU cores competition |
| **Priority queue** (user-initiated > background) | Don't block user action behind bg task |
| **30s timeout** per operation | Prevent hung isolates |
| **Cancellation token** support | User can cancel long operations |
| **Progress streaming** via `SendPort` | User sees actual progress, not spinner |

### 7.2 Isolate Usage Decision

| **Operation** | **Duration** | **Isolate?** | **Reason** |
|---|---|---|---|
| PDF merge | 2-15s | ✅ Yes | Heavy I/O + CPU |
| PDF split | 1-5s | ✅ Yes | Page extraction |
| PDF compress | 3-10s | ✅ Yes | Image resampling |
| Thumbnail gen | 0.5-2s/page | ✅ Yes | Image generation |
| Image to PDF | 1-5s | ✅ Yes | Encoding |
| Text search | 1-3s | ✅ Yes | Full-text scan |
| File encryption | 1-5s | ✅ Yes | AES processing |
| OCR (ML Kit) | 1-3s | ❌ No | ML Kit has own threads |
| File rename | <50ms | ❌ No | Not worth isolate overhead |
| Bookmark add | <10ms | ❌ No | Trivial DB insert |
| Settings change | <5ms | ❌ No | Hive is synchronous |

### 7.3 Progress Reporting Pattern

```dart
// In isolate
void _mergeInIsolate(MergeRequest request, SendPort progressPort) {
  final totalFiles = request.files.length;
  
  for (var i = 0; i < totalFiles; i++) {
    // Process file...
    final progress = (i + 1) / totalFiles;
    progressPort.send(MergeProgress(
      fraction: progress,
      currentFile: 'File ${i + 1} of $totalFiles',
      estimatedSecondsRemaining: _estimateRemaining(progress, elapsed),
    ));
  }
  
  progressPort.send(MergeComplete(outputPath: outputPath));
}

// In provider
@riverpod
class MergePdfs extends _$MergePdfs {
  Future<void> merge(List<String> files) async {
    state = const AsyncData(MergeState.processing(progress: 0));
    
    final result = await IsolateManager.instance.execute(
      task: (port) => _mergeInIsolate(MergeRequest(files: files), port),
      onProgress: (progress) {
        state = AsyncData(MergeState.processing(
          progress: progress.fraction,
          statusText: progress.currentFile,
          eta: progress.estimatedSecondsRemaining,
        ));
      },
      timeout: const Duration(seconds: 60),
    );
  }
}
```

---

## 8. STORAGE & I/O OPTIMIZATION

### 8.1 File Access Patterns

| **Pattern** | **When** | **Implementation** |
|---|---|---|
| **Sequential read** | Opening PDF | `File.readAsBytes()` – single I/O call |
| **Random access** | PDF page seeking | `RandomAccessFile` with `setPosition()` |
| **Streaming write** | Saving large PDF | `IOSink` – write in chunks to avoid OOM |
| **Batch operations** | File indexing | `Directory.list()` with `Stream` processing |
| **Atomic write** | Saving edits | Write to `.tmp`, rename on success (prevents corruption) |

### 8.2 Atomic Save Pattern

```dart
Future<Result<void>> saveAtomically(String path, Uint8List data) async {
  final tempPath = '$path.tmp';
  final backupPath = '$path.bak';
  
  try {
    // 1. Write to temp file
    await File(tempPath).writeAsBytes(data, flush: true);
    
    // 2. Backup original (if exists)
    final original = File(path);
    if (await original.exists()) {
      await original.rename(backupPath);
    }
    
    // 3. Move temp to final
    await File(tempPath).rename(path);
    
    // 4. Delete backup
    final backup = File(backupPath);
    if (await backup.exists()) {
      await backup.delete();
    }
    
    return const Result.success(null);
  } catch (e) {
    // Restore backup if save failed
    final backup = File(backupPath);
    if (await backup.exists()) {
      await backup.rename(path);
    }
    return Result.failure(PdfSaveFailure(details: e.toString()));
  }
}
```

### 8.3 Database Query Optimization

| **Query** | **Frequency** | **Optimization** |
|---|---|---|
| Recent files (top 20) | Every home load | Create **index** on `lastOpened DESC` |
| Search files by name | On keystroke | **LIKE with prefix**: `name LIKE 'query%'` (uses index) |
| Favorites list | On tab switch | Create **index** on `isFavorite WHERE isFavorite = true` |
| Annotations by page | On page load | Create **composite index** on `(fileId, pageNumber)` |
| File count per folder | On folder view | Cache count, invalidate on add/delete |

```dart
// Drift index definitions
@TableIndex(name: 'idx_files_last_opened', columns: {#lastOpened})
@TableIndex(name: 'idx_files_favorite', columns: {#isFavorite})
class FileEntries extends Table { ... }

@TableIndex(name: 'idx_annotations_file_page', columns: {#fileId, #pageNumber})
class Annotations extends Table { ... }
```

---

## 9. IMAGE & THUMBNAIL PIPELINE

### 9.1 Thumbnail Generation Strategy

| **When** | **Resolution** | **Format** | **Cache** |
|---|---|---|---|
| File first opened | Device-tier dependent | JPEG (quality 70%) | Disk: `cacheDir/thumbnails/` |
| Grid view visible | As above | As above | Memory LRU + disk |
| PDF page thumbnail | 150×195 max | PNG (transparency) | Memory only |

### 9.2 Image Processing Pipeline

```dart
class ImagePipeline {
  /// Resize image efficiently (without loading full resolution into memory)
  static Future<Uint8List> resizeForDisplay(
    String imagePath, {
    int maxDimension = 2048,
  }) async {
    // Use Flutter's image codec for efficient decoding
    final file = File(imagePath);
    final bytes = await file.readAsBytes();
    final codec = await ui.instantiateImageCodec(
      bytes,
      targetWidth: maxDimension, // Decode directly at target size
    );
    final frame = await codec.getNextFrame();
    
    // Convert to bytes for display
    final byteData = await frame.image.toByteData(
      format: ui.ImageByteFormat.png,
    );
    frame.image.dispose();
    codec.dispose();
    
    return byteData!.buffer.asUint8List();
  }
}
```

### 9.3 Thumbnail Disk Cache

| **Constraint** | **Value** | **Rationale** |
|---|---|---|
| Max cache size | 100 MB | ~1000 thumbnails at ~100KB each |
| Eviction policy | LRU (least recently accessed) | Keep actively viewed files cached |
| Max age | 30 days | Stale thumbnails regenerated on access |
| File naming | SHA-256 hash of path + modified date | Invalidates cache when file changes |

---

## 10. ANIMATION & UI PERFORMANCE

### 10.1 Animation Rules

| **Rule** | **Implementation** |
|---|---|
| Respect system reduced motion | Check `MediaQuery.of(context).disableAnimations` |
| Cap concurrent animations at 3 | Queue additional animations |
| Use Impeller-optimized curves | Avoid `Curves.elasticOut` (complex computation) |
| Pre-build `AnimationController` | Don't create controllers in `build()` |
| Use `TweenAnimationBuilder` for simple | Avoids manual controller management |

### 10.2 Glassmorphism Performance Rules (from UI/UX analysis)

| **Rule** | **Detail** |
|---|---|
| Max 3 `BackdropFilter` per screen | Each creates a separate save layer |
| Never in scrollable lists | Kills scroll FPS on all devices |
| 8px blur on medium tier, 16px on high | Blur radius = computation cost |
| Solid fallback on low tier | No `BackdropFilter` at all |
| Cache blur result for static content | Don't re-blur on every frame |

### 10.3 List Performance

```dart
// ✅ Optimized list configuration
ListView.builder(
  itemCount: files.length,
  itemExtent: 72, // Fixed height → skip layout phase
  addAutomaticKeepAlives: false, // Don't keep offscreen widgets alive
  addRepaintBoundaries: true, // Isolate repaint per item
  cacheExtent: 200, // Cache 200px above and below viewport
  itemBuilder: (context, index) {
    return FileTile(file: files[index]); // Must be const-constructible
  },
);
```

---

## 11. BATTERY & THERMAL MANAGEMENT

### 11.1 Battery-Conscious Design

| **Scenario** | **Optimization** |
|---|---|
| Background processing | Use `IsolateManager` priority queue – pause on low battery |
| Ad refresh | Reduce ad refresh rate from 60s to 120s on battery < 20% |
| Camera preview | Lower resolution preview, reduce frame rate to 24fps |
| File indexing | Skip full re-index on battery < 15% |
| Auto-save | Extend interval from 30s to 60s on battery < 20% |

### 11.2 Thermal Throttling Detection

```dart
class ThermalMonitor {
  static bool _isThrottled = false;
  
  static void checkThermalState() {
    // Detect if device is hot (operations taking 2x+ longer than expected)
    // Reduce isolate pool, disable animations, lower image quality
    if (_isThrottled) {
      IsolateManager.instance.maxConcurrent = 1;
      AppLogger.warning('Thermal throttling detected – reducing workload');
    }
  }
}
```

---

## 12. APK SIZE OPTIMIZATION

### 12.1 Size Budget (from TAD analysis)

| **Component** | **Size** | **Optimization** |
|---|---|---|
| Flutter engine | ~6 MB | Fixed – can't reduce |
| Dart AOT code | ~8 MB | Tree-shaking, remove unused packages |
| Syncfusion PDF | ~4 MB | Required – no alternative with same quality |
| ML Kit OCR | ~6 MB | **On-demand download** (not bundled) |
| Google Ads | ~500 KB | Fixed |
| Drift + SQLite | ~1.5 MB | Fixed |
| Hive | ~200 KB | Fixed |
| Fonts (Inter) | ~300 KB | Subset to Latin + Cyrillic only |
| Assets | ~4 MB | Compress PNGs, SVG where possible |
| **Total APK** | **~30 MB** | Without OCR model |
| **AAB download** | **~20 MB** | Per-ABI split via Play Store |

### 12.2 Optimization Techniques

```yaml
# pubspec.yaml – tree shaking
flutter:
  assets:
    - assets/icons/     # Only SVGs, no PNGs
    - assets/lottie/    # Max 3 files, < 50KB each
  fonts:
    - family: Inter
      fonts:
        - asset: fonts/Inter-Regular.ttf
        - asset: fonts/Inter-SemiBold.ttf
          weight: 600
        - asset: fonts/Inter-Bold.ttf
          weight: 700
  # Don't include unused fonts/weights
```

```bash
# Build with split APKs
flutter build apk --release --split-per-abi

# Analyze what's taking space
flutter build apk --release --analyze-size
```

### 12.3 R8 / ProGuard Shrinking

```groovy
// android/app/build.gradle
buildTypes {
    release {
        minifyEnabled true       // Code shrinking (R8)
        shrinkResources true     // Remove unused resources
        proguardFiles(
            getDefaultProguardFile('proguard-android-optimize.txt'),
            'proguard-rules.pro'
        )
    }
}
```

---

## 13. PERFORMANCE MONITORING & PROFILING

### 13.1 Built-In Monitoring

```dart
class PerformanceTracker {
  static final Map<String, List<int>> _timings = {};
  
  static Future<T> track<T>(String name, Future<T> Function() operation) async {
    final sw = Stopwatch()..start();
    try {
      return await operation();
    } finally {
      sw.stop();
      _timings.putIfAbsent(name, () => []).add(sw.elapsedMilliseconds);
      
      AppLogger.performance('$name: ${sw.elapsedMilliseconds}ms');
      
      // Alert on slow operations
      final threshold = _thresholds[name] ?? 5000;
      if (sw.elapsedMilliseconds > threshold) {
        AppLogger.warning('$name exceeded ${threshold}ms threshold!');
        if (kReleaseMode) {
          FirebaseCrashlytics.instance.log(
            'SLOW_OP: $name took ${sw.elapsedMilliseconds}ms (threshold: ${threshold}ms)',
          );
        }
      }
    }
  }

  static final Map<String, int> _thresholds = {
    'pdf_open': 3000,
    'pdf_save': 5000,
    'pdf_merge': 15000,
    'page_render': 500,
    'thumbnail_gen': 2000,
    'ocr_page': 4000,
    'file_index': 5000,
    'db_query': 100,
  };

  /// Get P50 and P95 for a tracked operation
  static Map<String, int> getPercentiles(String name) {
    final times = _timings[name] ?? [];
    if (times.isEmpty) return {};
    times.sort();
    return {
      'p50': times[times.length ~/ 2],
      'p95': times[(times.length * 0.95).floor()],
      'count': times.length,
    };
  }
}
```

### 13.2 DevTools Profiling Checklist

| **Check** | **Tool** | **Target** | **Command** |
|---|---|---|---|
| Startup trace | `--trace-startup` | < 3s to first frame | `flutter run --trace-startup` |
| Frame rendering | Performance overlay | No red bars (< 16.67ms) | `flutter run --profile` |
| Memory leaks | DevTools Memory tab | No monotonic increase | Manual: navigate back and forth |
| Widget rebuilds | DevTools Widget Inspector | Minimal rebuild count | Enable "Track widget rebuilds" |
| HTTP calls | DevTools Network tab | Zero (offline app!) | Should see nothing |
| CPU hotspots | DevTools CPU Profiler | No single function > 10% | Profile during PDF operations |

---

## 14. PERFORMANCE WORKFLOW DIAGRAMS

### 14.1 Device-Tier Adaptive Pipeline

```mermaid
graph TD
    LAUNCH["App Launch"] --> DETECT["Detect Device Tier<br/>RAM + CPU check"]
    
    DETECT --> LOW{"≤ 3GB RAM?"}
    LOW -->|Yes| CONFIG_LOW["Low Tier Config<br/>1 isolate, 15MB cache<br/>No glass, no Lottie<br/>1024px images"]
    LOW -->|No| MED{"≤ 6GB RAM?"}
    MED -->|Yes| CONFIG_MED["Medium Tier Config<br/>2 isolates, 30MB cache<br/>Glass 8px, Lottie simple<br/>2048px images"]
    MED -->|No| CONFIG_HIGH["High Tier Config<br/>2 isolates, 50MB cache<br/>Glass 16px, Lottie full<br/>4096px images"]

    CONFIG_LOW & CONFIG_MED & CONFIG_HIGH --> PROVIDER["AdaptiveConfig Provider<br/>available to all widgets"]

    PROVIDER --> GLASS{"Need glass<br/>effect?"}
    GLASS -->|"Low tier"| SOLID["Solid background"]
    GLASS -->|"Med/High"| BLUR["BackdropFilter"]

    PROVIDER --> THUMB{"Generate<br/>thumbnail?"}
    THUMB -->|"Low"| SMALL["60×80px JPEG"]
    THUMB -->|"Med"| MEDIUM["100×130px JPEG"]
    THUMB -->|"High"| LARGE["150×195px JPEG"]

    style CONFIG_LOW fill:#FFCDD2,stroke:#B71C1C
    style CONFIG_MED fill:#FFF9C4,stroke:#F57F17
    style CONFIG_HIGH fill:#C8E6C9,stroke:#2E7D32
```

### 14.2 Memory Pressure Response

```mermaid
graph TD
    SYSTEM["System Memory<br/>Pressure Signal"] --> STAGE1["Stage 1: Clear Caches"]
    STAGE1 --> CLEAR_THUMB["Clear thumbnail cache"]
    STAGE1 --> CLEAR_IMAGE["Clear ImageCache"]
    STAGE1 --> CLEAR_LRU["Evict 50% of LRU"]

    CLEAR_THUMB & CLEAR_IMAGE & CLEAR_LRU --> CHECK1{"Memory<br/>recovered?"}
    CHECK1 -->|Yes| DONE["Resume normal"]
    CHECK1 -->|No| STAGE2["Stage 2: Reduce Quality"]

    STAGE2 --> REDUCE_PAGES["Page window: ±0"]
    STAGE2 --> REDUCE_RES["Image quality: 50%"]

    REDUCE_PAGES & REDUCE_RES --> CHECK2{"Memory<br/>recovered?"}
    CHECK2 -->|Yes| DONE
    CHECK2 -->|No| STAGE3["Stage 3: Emergency"]

    STAGE3 --> CLOSE_BG["Dispose background<br/>providers"]
    STAGE3 --> LOG_WARN["Log warning to<br/>Crashlytics"]

    style DONE fill:#C8E6C9,stroke:#2E7D32
    style STAGE3 fill:#FFCDD2,stroke:#B71C1C
```

### 14.3 PDF Page Loading Pipeline

```mermaid
graph LR
    subgraph Request["User Action"]
        SCROLL["User scrolls<br/>to page N"]
    end

    subgraph Cache["Cache Check"]
        LRU{"Page N<br/>in LRU?"}
    end

    subgraph Load["Load Pipeline"]
        SEEK["RandomAccessFile<br/>seek to page offset"]
        PARSE["Parse page<br/>structure"]
        RENDER["Rasterize at<br/>screen DPI"]
        STORE["Store in<br/>LRU cache"]
    end

    subgraph Display["Display"]
        SHOW["Show rendered<br/>page"]
        PREFETCH["Prefetch<br/>page N±1"]
    end

    SCROLL --> LRU
    LRU -->|"Cache HIT"| SHOW
    LRU -->|"Cache MISS"| SEEK
    SEEK --> PARSE --> RENDER --> STORE --> SHOW
    SHOW --> PREFETCH
    PREFETCH --> LRU

    style SHOW fill:#C8E6C9,stroke:#2E7D32
```

### 14.4 Startup Critical Path

```mermaid
gantt
    title App Startup (Target: < 3s to interactive)
    dateFormat X
    axisFormat %Ls

    section Blocking
    Native splash              :s1, 0, 200
    Flutter engine             :s2, 200, 700
    Device tier detect         :s3, 900, 50
    Database + Hive (parallel) :s4, 900, 250
    Settings load              :s5, 1150, 50
    First frame render         :milestone, m1, 1200, 0

    section Deferred
    Ad SDK init                :d1, 1200, 500
    Crash recovery check       :d2, 1200, 100
    Analytics init             :d3, 1200, 200
    File indexing (bg)         :d4, 1700, 2000

    section On-Demand
    Camera (if scanner opened) :o1, 4000, 500
    OCR model (if OCR used)    :o2, 4000, 3000
```
