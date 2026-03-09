# 🔄 PDF PRO Editor – State Management Specification
## Complete Riverpod Architecture – Extended Edition

**Version:** 7.1.0 | **Last Updated:** March 2026  
**Context:** Offline-first Flutter app | Riverpod 2.5+ (code-gen) | Clean Architecture  
**Source:** Synthesized from enhanced TAD (architecture), PRD (features), UI/UX (screens), error handling, and database schema

---

## 📋 TABLE OF CONTENTS
1. [State Management Philosophy](#1-state-management-philosophy)
2. [Riverpod Configuration](#2-riverpod-configuration)
3. [Provider Type Decision Guide](#3-provider-type-decision-guide)
4. [Complete Provider Catalog](#4-complete-provider-catalog)
5. [State Class Definitions](#5-state-class-definitions)
6. [Feature State Machines](#6-feature-state-machines)
7. [Provider Dependency Graph](#7-provider-dependency-graph)
8. [Caching & Invalidation Strategy](#8-caching--invalidation-strategy)
9. [Error State Handling in Providers](#9-error-state-handling-in-providers)
10. [Provider Testing Patterns](#10-provider-testing-patterns)
11. [Anti-Patterns to Avoid](#11-anti-patterns-to-avoid)
12. [State Management Workflow Diagrams](#12-state-management-workflow-diagrams)

---

## 1. STATE MANAGEMENT PHILOSOPHY

### 1.1 Core Principles

| **Principle** | **Rule** | **Rationale** |
|---|---|---|
| **Providers are the API** | Widgets never call repositories or use cases directly | Single entry point for all data access |
| **AsyncValue everywhere** | All async data uses `AsyncValue<T>` (loading/data/error) | Unified loading/error handling pattern |
| **Surgical rebuilds** | Use `select()` to watch specific fields | Avoid rebuilding entire widget trees |
| **Auto-dispose by default** | Use `@riverpod` (auto-dispose) unless explicitly needed | Prevent memory leaks from unused providers |
| **Keep providers thin** | Business logic in use cases, not providers | Providers orchestrate, don't compute |
| **Immutable state** | State classes are `@freezed` or `const` | Predictable state transitions, easy debugging |

### 1.2 Layer Responsibilities

```
┌─────────────────────────────────────────────────┐
│  WIDGET LAYER                                    │
│  • Watches providers via ref.watch()             │
│  • Calls provider methods via ref.read()         │
│  • NEVER imports repositories or use cases       │
├─────────────────────────────────────────────────┤
│  PROVIDER LAYER (this document)                  │
│  • Orchestrates use cases                        │
│  • Manages AsyncValue<State> lifecycle           │
│  • Handles caching and invalidation              │
│  • Maps Result<T> → AsyncValue<T>                │
├─────────────────────────────────────────────────┤
│  USE CASE LAYER                                  │
│  • Single responsibility operations              │
│  • Returns Result<T>                             │
│  • Contains business rules and validation        │
├─────────────────────────────────────────────────┤
│  REPOSITORY LAYER                                │
│  • Data access (DB, file system, PDF engine)     │
│  • Exception → Result.failure() mapping          │
│  • Implements interfaces from domain             │
└─────────────────────────────────────────────────┘
```

---

## 2. RIVERPOD CONFIGURATION

### 2.1 Dependencies

```yaml
# pubspec.yaml
dependencies:
  flutter_riverpod: ^2.5.1
  riverpod_annotation: ^2.3.5

dev_dependencies:
  riverpod_generator: ^2.4.0
  build_runner: ^2.4.8
  custom_lint: ^0.6.2
  riverpod_lint: ^2.3.10
```

### 2.2 Code Generation

```bash
# Generate providers (run after any @riverpod change)
dart run build_runner build --delete-conflicting-outputs

# Watch mode during development
dart run build_runner watch --delete-conflicting-outputs
```

### 2.3 App Root Setup

```dart
// lib/main.dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize services BEFORE ProviderScope
  await Future.wait([
    DeviceTierDetector.detect(),
    AppDatabase.initialize(),
    HiveService.initialize(),
  ]);
  final settings = await SettingsService.load();

  runApp(
    ProviderScope(
      overrides: [
        // Pre-computed overrides for instant availability
        settingsServiceProvider.overrideWithValue(settings),
        appDatabaseProvider.overrideWithValue(AppDatabase.instance),
      ],
      observers: [
        if (kDebugMode) _ProviderLogger(), // Debug logging
      ],
      child: const PdfProApp(),
    ),
  );
}

class _ProviderLogger extends ProviderObserver {
  @override
  void didUpdateProvider(ProviderBase provider, Object? prev, Object? next, ProviderContainer container) {
    debugPrint('[Provider] ${provider.name ?? provider.runtimeType}: $next');
  }
}
```

---

## 3. PROVIDER TYPE DECISION GUIDE

### 3.1 Which Provider Type?

| **Scenario** | **Provider Type** | **Example** |
|---|---|---|
| Static service/config (never changes) | `@riverpod` (FutureProvider or plain) | `adaptiveConfigProvider`, `appDatabaseProvider` |
| Fetch data once, auto-dispose | `@riverpod` (async function) | `pdfDocumentProvider(path)` |
| Mutable state with methods | `@riverpod class ... extends _$...` (Notifier) | `fileBrowserProvider`, `editorProvider` |
| Async mutable state | `@riverpod class ... extends _$...` (AsyncNotifier) | `pdfViewerProvider`, `mergeProvider` |
| Family (parameterized) | `@riverpod` with parameter | `bookmarksProvider(fileId)`, `annotationsProvider(fileId, page)` |
| Global app state (survives navigation) | `@Riverpod(keepAlive: true)` | `premiumStateProvider`, `themeProvider` |
| Stream from DB | `@riverpod Stream<T>` | `watchRecentFilesProvider` |

### 3.2 Decision Flowchart

```
Is the data async?
├── No → Is it mutable?
│   ├── No → Plain @riverpod function
│   └── Yes → @riverpod class (Notifier)
└── Yes → Is it mutable?
    ├── No → Is it a stream?
    │   ├── Yes → @riverpod Stream<T>
    │   └── No → @riverpod Future<T>
    └── Yes → @riverpod class (AsyncNotifier)

Should it survive navigation?
├── Yes → @Riverpod(keepAlive: true)
└── No → @riverpod (default auto-dispose)

Does it need parameters?
├── Yes → Add parameters to function/build method (Family)
└── No → No parameters needed
```

---

## 4. COMPLETE PROVIDER CATALOG

### 4.1 Core / App-Level Providers

| **Provider** | **Type** | **Keep Alive** | **Watches** | **Purpose** |
|---|---|---|---|---|
| `appDatabaseProvider` | Override | ✅ Yes | — | Drift database instance |
| `settingsServiceProvider` | Override | ✅ Yes | — | Hive settings wrapper |
| `adaptiveConfigProvider` | Provider | ✅ Yes | — | Device tier config |
| `themeProvider` | NotifierProvider | ✅ Yes | `settingsService` | ThemeMode (light/dark/amoled/system) |
| `localeProvider` | NotifierProvider | ✅ Yes | `settingsService` | App locale override |
| `premiumStateProvider` | AsyncNotifierProvider | ✅ Yes | `appDatabase` | Premium subscription status |
| `appLockProvider` | NotifierProvider | ✅ Yes | `settingsService` | App lock state machine |

### 4.2 File Browser Providers

| **Provider** | **Type** | **Keep Alive** | **Watches** | **Purpose** |
|---|---|---|---|---|
| `recentFilesProvider` | StreamProvider | ❌ | `fileDao` | Watch recent 20 files (home) |
| `fileBrowserProvider` | AsyncNotifierProvider | ❌ | `fileDao` | File list with sort/filter/search |
| `fileSortProvider` | NotifierProvider | ❌ | `settingsService` | Current sort params (field + direction) |
| `fileSelectionProvider` | NotifierProvider | ❌ | — | Multi-select state |
| `searchQueryProvider` | StateProvider | ❌ | — | Current search text |
| `searchResultsProvider` | FutureProvider | ❌ | `searchQuery`, `fileDao` | Debounced search results |
| `favoritesProvider` | FutureProvider | ❌ | `fileDao` | Favorite files list |

### 4.3 PDF Viewer Providers

| **Provider** | **Type** | **Keep Alive** | **Watches** | **Purpose** |
|---|---|---|---|---|
| `pdfDocumentProvider(path)` | AsyncNotifierProvider | ❌ | `pdfRepo` | Open & hold PDF document |
| `currentPageProvider(path)` | NotifierProvider | ❌ | — | Current page index |
| `zoomLevelProvider(path)` | NotifierProvider | ❌ | — | Current zoom factor |
| `readingModeProvider` | NotifierProvider | ❌ | `settingsService` | Day/night/sepia |
| `bookmarksProvider(fileId)` | StreamProvider | ❌ | `bookmarkDao` | Bookmarks for file |
| `isPageBookmarkedProvider(fileId, page)` | FutureProvider | ❌ | `bookmarkDao` | Single page bookmark check |
| `pdfSearchProvider(path)` | AsyncNotifierProvider | ❌ | `pdfRepo` | In-PDF text search |
| `viewerPanelProvider` | NotifierProvider | ❌ | — | Which panel is open (none/thumbnails/bookmarks/search) |

### 4.4 PDF Editor Providers

| **Provider** | **Type** | **Keep Alive** | **Watches** | **Purpose** |
|---|---|---|---|---|
| `editorProvider(path)` | AsyncNotifierProvider | ❌ | `pdfDocumentProvider`, `annotationDao` | Editor state (tool, color, thickness) |
| `annotationsProvider(fileId, page)` | FutureProvider | ❌ | `annotationDao` | Annotations for current page |
| `activeToolProvider` | NotifierProvider | ❌ | — | Current editor tool |
| `toolConfigProvider` | NotifierProvider | ❌ | `settingsService` | Color, thickness, opacity |
| `undoRedoProvider(path)` | NotifierProvider | ❌ | — | Undo/redo stack |
| `editorDirtyProvider(path)` | Provider | ❌ | `undoRedoProvider` | Whether unsaved changes exist |
| `signatureListProvider` | FutureProvider | ❌ | `signatureDao` | Saved signatures |
| `autoSaveProvider(path)` | NotifierProvider | ❌ | `editorDirtyProvider` | 30s auto-save timer |

### 4.5 Tool Providers

| **Provider** | **Type** | **Keep Alive** | **Watches** | **Purpose** |
|---|---|---|---|---|
| `mergeProvider` | AsyncNotifierProvider | ❌ | `premiumState` | Merge files state + progress |
| `splitProvider` | AsyncNotifierProvider | ❌ | `premiumState` | Split PDF state + progress |
| `compressProvider` | AsyncNotifierProvider | ❌ | `premiumState` | Compress state + progress |
| `imageToPdfProvider` | AsyncNotifierProvider | ❌ | `premiumState` | Image conversion state |
| `ocrProvider` | AsyncNotifierProvider | ❌ | `premiumState` | OCR processing state |
| `encryptProvider` | AsyncNotifierProvider | ❌ | — | Add/remove PDF password |
| `watermarkProvider` | AsyncNotifierProvider | ❌ | `premiumState` | Add watermark state |
| `scannerProvider` | AsyncNotifierProvider | ❌ | — | Camera scan flow |
| `selectedFilesProvider` | NotifierProvider | ❌ | — | Files selected for merge/batch |

### 4.6 Utility Providers

| **Provider** | **Type** | **Keep Alive** | **Watches** | **Purpose** |
|---|---|---|---|---|
| `recycleBinProvider` | FutureProvider | ❌ | `recycleBinDao` | Recycle bin items |
| `operationHistoryProvider` | FutureProvider | ❌ | `opHistoryDao` | Usage history |
| `dailyLimitProvider(op)` | FutureProvider | ❌ | `opHistoryDao` | Remaining daily operations |
| `storageInfoProvider` | FutureProvider | ❌ | — | Available disk space |
| `permissionProvider` | AsyncNotifierProvider | ✅ Yes | — | Storage/camera permission state |

### 4.7 Provider Count Summary

| **Category** | **Providers** |
|---|---|
| Core / App | 7 |
| File Browser | 7 |
| PDF Viewer | 8 |
| PDF Editor | 8 |
| Tools | 9 |
| Utility | 5 |
| **Total** | **44 providers** |

---

## 5. STATE CLASS DEFINITIONS

### 5.1 File Browser State

```dart
@freezed
class FileBrowserState with _$FileBrowserState {
  const factory FileBrowserState({
    required List<FileEntry> files,
    required FileSortConfig sort,
    required FileViewMode viewMode,
    @Default('') String searchQuery,
    @Default(false) bool isSearching,
    @Default({}) Set<int> selectedIds,
  }) = _FileBrowserState;
}

enum FileViewMode { list, grid }

@freezed
class FileSortConfig with _$FileSortConfig {
  const factory FileSortConfig({
    @Default(FileSortField.date) FileSortField field,
    @Default(false) bool ascending,
  }) = _FileSortConfig;
}

enum FileSortField { name, date, size }
```

### 5.2 PDF Viewer State

```dart
@freezed
class PdfViewerState with _$PdfViewerState {
  const factory PdfViewerState({
    required PdfDocument document,
    required String filePath,
    required int totalPages,
    @Default(1) int currentPage,
    @Default(1.0) double zoomLevel,
    @Default(ReadingMode.day) ReadingMode readingMode,
    @Default(ViewerPanel.none) ViewerPanel activePanel,
  }) = _PdfViewerState;
}

enum ReadingMode { day, night, sepia }
enum ViewerPanel { none, thumbnails, bookmarks, search }
```

### 5.3 PDF Editor State

```dart
@freezed
class EditorState with _$EditorState {
  const factory EditorState({
    required PdfDocument document,
    required String filePath,
    @Default(EditorTool.none) EditorTool activeTool,
    @Default(ToolConfig()) ToolConfig toolConfig,
    @Default([]) List<AnnotationEntity> currentPageAnnotations,
    @Default(false) bool isDirty,
    @Default(false) bool isSaving,
  }) = _EditorState;
}

enum EditorTool { none, highlight, draw, text, image, signature, shape, eraser }

@freezed
class ToolConfig with _$ToolConfig {
  const factory ToolConfig({
    @Default(Color(0xFFFF0000)) Color color,
    @Default(2.0) double strokeWidth,
    @Default(1.0) double opacity,
    @Default(Color(0xFFFFEB3B)) Color highlightColor,
    @Default(ShapeType.rectangle) ShapeType shapeType,
  }) = _ToolConfig;
}

enum ShapeType { rectangle, circle, line, arrow }
```

### 5.4 Tool Operation State

```dart
/// Generic state for all tool operations (merge, split, compress, etc.)
@freezed
class ToolOperationState with _$ToolOperationState {
  const factory ToolOperationState.idle() = _Idle;
  const factory ToolOperationState.selecting({
    required List<String> selectedFiles,
  }) = _Selecting;
  const factory ToolOperationState.processing({
    required double progress,
    required String statusText,
    int? estimatedSecondsRemaining,
  }) = _Processing;
  const factory ToolOperationState.success({
    required String outputPath,
    String? message,
  }) = _Success;
  const factory ToolOperationState.failure({
    required AppFailure error,
  }) = _Failure;
}
```

### 5.5 Premium State

```dart
@freezed
class PremiumStatus with _$PremiumStatus {
  const factory PremiumStatus({
    required bool isActive,
    required SubscriptionType type,
    DateTime? expiresAt,
    @Default({}) Map<String, int> dailyUsage,
    @Default({}) Map<String, int> dailyLimits,
  }) = _PremiumStatus;
  
  bool canPerform(String operation) {
    if (isActive) return true;
    final used = dailyUsage[operation] ?? 0;
    final limit = dailyLimits[operation] ?? 3;
    return used < limit;
  }
  
  int remainingOperations(String operation) {
    if (isActive) return 999;
    final used = dailyUsage[operation] ?? 0;
    final limit = dailyLimits[operation] ?? 3;
    return (limit - used).clamp(0, limit);
  }
}

enum SubscriptionType { none, monthly, yearly, lifetime }
```

### 5.6 App Lock State

```dart
@freezed
class AppLockState with _$AppLockState {
  const factory AppLockState.unlocked() = _Unlocked;
  const factory AppLockState.locked({
    @Default(0) int failedAttempts,
    @Default(5) int maxAttempts,
  }) = _Locked;
  const factory AppLockState.cooldown({
    required int secondsRemaining,
    required int failedAttempts,
  }) = _Cooldown;
}
```

---

## 6. FEATURE STATE MACHINES

### 6.1 PDF Viewer State Machine

```dart
@riverpod
class PdfViewer extends _$PdfViewer {
  @override
  FutureOr<PdfViewerState> build(String filePath) async {
    // Auto-dispose: clean up document when navigating away
    ref.onDispose(() {
      state.valueOrNull?.document.dispose();
    });

    // Load document
    final result = await ref.read(openPdfUseCaseProvider).call(filePath);
    
    return result.when(
      success: (doc) => PdfViewerState(
        document: doc,
        filePath: filePath,
        totalPages: doc.pageCount,
      ),
      failure: (error) => throw error, // AsyncValue handles as error state
    );
  }

  void goToPage(int page) {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData(current.copyWith(
      currentPage: page.clamp(1, current.totalPages),
    ));
  }

  void setZoom(double zoom) {
    state = state.whenData((s) => s.copyWith(zoomLevel: zoom.clamp(0.5, 5.0)));
  }

  void setReadingMode(ReadingMode mode) {
    state = state.whenData((s) => s.copyWith(readingMode: mode));
    ref.read(settingsServiceProvider).setReadingMode(mode.name);
  }

  void togglePanel(ViewerPanel panel) {
    state = state.whenData((s) => s.copyWith(
      activePanel: s.activePanel == panel ? ViewerPanel.none : panel,
    ));
  }

  Future<void> addBookmark({String label = ''}) async {
    final page = state.valueOrNull?.currentPage;
    final fileId = state.valueOrNull?.document.id;
    if (page == null || fileId == null) return;

    await ref.read(addBookmarkUseCaseProvider).call(
      fileId: fileId, pageNumber: page, label: label,
    );
    // Invalidate bookmark providers to refresh
    ref.invalidate(bookmarksProvider(fileId));
    ref.invalidate(isPageBookmarkedProvider(fileId, page));
  }
}
```

### 6.2 Merge Tool State Machine

```dart
@riverpod
class MergeTool extends _$MergeTool {
  @override
  ToolOperationState build() => const ToolOperationState.idle();

  void selectFiles(List<String> files) {
    state = ToolOperationState.selecting(selectedFiles: files);
  }

  void addFile(String path) {
    final current = state;
    if (current is _Selecting) {
      state = ToolOperationState.selecting(
        selectedFiles: [...current.selectedFiles, path],
      );
    }
  }

  void removeFile(int index) {
    final current = state;
    if (current is _Selecting) {
      final files = List<String>.from(current.selectedFiles)..removeAt(index);
      state = ToolOperationState.selecting(selectedFiles: files);
    }
  }

  void reorderFiles(int oldIndex, int newIndex) {
    final current = state;
    if (current is _Selecting) {
      final files = List<String>.from(current.selectedFiles);
      final item = files.removeAt(oldIndex);
      files.insert(newIndex, item);
      state = ToolOperationState.selecting(selectedFiles: files);
    }
  }

  Future<void> merge() async {
    final current = state;
    if (current is! _Selecting) return;

    // Premium gate check
    final canProceed = await ref.read(premiumStateProvider.future);
    if (!canProceed.canPerform('merge')) {
      state = ToolOperationState.failure(
        error: const FreeTierLimitFailure(),
      );
      return;
    }

    state = const ToolOperationState.processing(
      progress: 0, statusText: 'Preparing...',
    );

    final result = await ref.read(mergePdfsUseCaseProvider).call(
      files: current.selectedFiles,
      onProgress: (progress, status) {
        state = ToolOperationState.processing(
          progress: progress,
          statusText: status,
        );
      },
    );

    result.when(
      success: (outputPath) {
        state = ToolOperationState.success(
          outputPath: outputPath,
          message: 'Files merged successfully!',
        );
        // Log operation for daily limit tracking
        ref.read(operationHistoryDaoProvider).logOperation(
          type: 'merge', success: true,
        );
        // Refresh file list
        ref.invalidate(recentFilesProvider);
      },
      failure: (error) {
        state = ToolOperationState.failure(error: error);
      },
    );
  }

  void reset() {
    state = const ToolOperationState.idle();
  }
}
```

### 6.3 Editor with Undo/Redo

```dart
@riverpod
class UndoRedo extends _$UndoRedo {
  @override
  UndoRedoState build(String filePath) => const UndoRedoState(
    undoStack: [],
    redoStack: [],
  );

  void push(EditorAction action) {
    state = state.copyWith(
      undoStack: [...state.undoStack, action],
      redoStack: [], // Clear redo on new action
    );
  }

  EditorAction? undo() {
    if (state.undoStack.isEmpty) return null;
    final action = state.undoStack.last;
    state = state.copyWith(
      undoStack: state.undoStack.sublist(0, state.undoStack.length - 1),
      redoStack: [...state.redoStack, action],
    );
    return action;
  }

  EditorAction? redo() {
    if (state.redoStack.isEmpty) return null;
    final action = state.redoStack.last;
    state = state.copyWith(
      undoStack: [...state.undoStack, action],
      redoStack: state.redoStack.sublist(0, state.redoStack.length - 1),
    );
    return action;
  }
}

@freezed
class UndoRedoState with _$UndoRedoState {
  const factory UndoRedoState({
    required List<EditorAction> undoStack,
    required List<EditorAction> redoStack,
  }) = _UndoRedoState;

  bool get canUndo => undoStack.isNotEmpty;
  bool get canRedo => redoStack.isNotEmpty;
}

@freezed
class EditorAction with _$EditorAction {
  const factory EditorAction.addAnnotation(AnnotationEntity annotation) = _AddAnnotation;
  const factory EditorAction.removeAnnotation(AnnotationEntity annotation) = _RemoveAnnotation;
  const factory EditorAction.modifyAnnotation({
    required AnnotationEntity before,
    required AnnotationEntity after,
  }) = _ModifyAnnotation;
}
```

---

## 7. PROVIDER DEPENDENCY GRAPH

### 7.1 Core Dependencies

```
appDatabaseProvider ──────────┐
                              ├──→ fileDaoProvider
                              ├──→ bookmarkDaoProvider
                              ├──→ annotationDaoProvider
                              ├──→ operationHistoryDaoProvider
                              └──→ premiumStateDaoProvider

settingsServiceProvider ──────┐
                              ├──→ themeProvider
                              ├──→ localeProvider
                              ├──→ fileSortProvider
                              └──→ readingModeProvider
```

### 7.2 Feature Dependencies

```
File Browser:
  fileDaoProvider ─────→ fileBrowserProvider
  fileSortProvider ────→ fileBrowserProvider
  searchQueryProvider ─→ searchResultsProvider ←── fileDaoProvider

PDF Viewer:
  pdfDocumentProvider(path) ←── openPdfUseCaseProvider ←── pdfRepoProvider
  bookmarksProvider(fileId) ←── bookmarkDaoProvider
  currentPageProvider(path) ◇── pdfDocumentProvider(path)

PDF Editor:
  editorProvider(path) ←── pdfDocumentProvider(path)
                       ←── annotationDaoProvider
  undoRedoProvider(path) ◇── editorProvider(path)
  autoSaveProvider(path) ←── editorDirtyProvider(path)

Tools:
  mergeProvider ←── mergePdfsUseCaseProvider ←── pdfRepoProvider
                ←── premiumStateProvider
                ←── operationHistoryDaoProvider
  (same pattern for split, compress, convert, ocr)
```

> **Legend:** `←──` = watches/reads, `◇──` = watches specific field via `select()`

---

## 8. CACHING & INVALIDATION STRATEGY

### 8.1 Cache Rules

| **Data** | **Cache Duration** | **Invalidation Trigger** | **Method** |
|---|---|---|---|
| Recent files | Stream (always live) | DB change | Drift `watch()` auto-updates |
| File list | Until sort/filter change | Sort change, file add/delete | `ref.invalidate(fileBrowserProvider)` |
| PDF document | Until navigation away | Auto-dispose | Provider auto-dispose |
| Bookmarks | Stream (always live) | Bookmark add/remove | Drift `watch()` |
| Annotations (per page) | Until page change | Annotation add/edit/delete | `ref.invalidate(annotationsProvider(fileId, page))` |
| Premium status | Until app restart or purchase | Purchase callback | `ref.invalidate(premiumStateProvider)` |
| Daily limits | Until day change or operation | Operation logged | `ref.invalidate(dailyLimitProvider(op))` |
| Signatures | Until signature added/deleted | Signature CRUD | `ref.invalidate(signatureListProvider)` |

### 8.2 Invalidation Patterns

```dart
// Pattern 1: Invalidate after mutation (most common)
Future<void> deleteFile(int fileId) async {
  await ref.read(fileRepoProvider).delete(fileId);
  ref.invalidate(fileBrowserProvider);      // Refresh file list
  ref.invalidate(recentFilesProvider);      // Refresh home screen
  ref.invalidate(bookmarksProvider(fileId)); // Cleanup bookmarks
}

// Pattern 2: Cross-provider invalidation
Future<void> savePdf(String path) async {
  await ref.read(savePdfUseCaseProvider).call(path, annotations);
  ref.invalidate(fileBrowserProvider);             // File size changed
  ref.invalidate(annotationsProvider(fileId, page)); // Saved state
  state = state.whenData((s) => s.copyWith(isDirty: false));
}

// Pattern 3: Selective invalidation via family
void onPageChange(int newPage) {
  final oldPage = state.valueOrNull?.currentPage;
  if (oldPage != null) {
    // Don't invalidate old page – it's cached for back-navigation
    ref.invalidate(annotationsProvider(fileId, newPage)); // Load new page
  }
}
```

---

## 9. ERROR STATE HANDLING IN PROVIDERS

### 9.1 Result → AsyncValue Mapping

```dart
// Standard pattern: map Result<T> to AsyncValue<T>
@riverpod
class PdfDocument extends _$PdfDocument {
  @override
  FutureOr<PdfViewerState> build(String path) async {
    final result = await ref.read(openPdfUseCaseProvider).call(path);
    
    return result.when(
      success: (doc) => PdfViewerState(document: doc, ...),
      failure: (error) => throw error, // Becomes AsyncError(error)
    );
  }
}

// In widget:
Widget build(BuildContext context, WidgetRef ref) {
  final pdfState = ref.watch(pdfDocumentProvider(path));
  
  return pdfState.when(
    loading: () => const LoadingSpinner(),
    error: (error, stack) => ErrorStateWidget(
      failure: error is AppFailure ? error : UnknownFailure(),
      onRetry: () => ref.invalidate(pdfDocumentProvider(path)),
    ),
    data: (state) => PdfViewerBody(state: state),
  );
}
```

### 9.2 Recoverable vs Non-Recoverable in UI

```dart
Widget build(BuildContext context, WidgetRef ref) {
  final state = ref.watch(pdfDocumentProvider(path));
  
  return state.when(
    loading: () => const PdfSkeleton(),
    error: (error, _) {
      if (error is AppFailure && error.isRecoverable) {
        return ErrorStateWidget(
          failure: error as AppFailure,
          onRetry: () => ref.invalidate(pdfDocumentProvider(path)),
        );
      }
      // Non-recoverable: show error with go-back only
      return ErrorStateWidget(
        failure: error is AppFailure ? error as AppFailure : const UnknownFailure(),
        onRetry: null,
        onGoBack: () => Navigator.of(context).pop(),
      );
    },
    data: (state) => PdfViewerBody(state: state),
  );
}
```

---

## 10. PROVIDER TESTING PATTERNS

### 10.1 Testing a Notifier

```dart
group('FileBrowserProvider', () {
  late ProviderContainer container;
  late MockFileDao mockFileDao;

  setUp(() {
    mockFileDao = MockFileDao();
    container = ProviderContainer(overrides: [
      fileDaoProvider.overrideWithValue(mockFileDao),
    ]);
    addTearDown(container.dispose);
  });

  test('loads files sorted by date descending', () async {
    when(() => mockFileDao.getAllFiles(sortBy: 'date', ascending: false))
        .thenAnswer((_) async => [TestData.sampleFile(name: 'a.pdf')]);

    final notifier = container.read(fileBrowserProvider.notifier);
    await container.read(fileBrowserProvider.future);

    final state = container.read(fileBrowserProvider).valueOrNull!;
    expect(state.files.length, 1);
    expect(state.files.first.name, 'a.pdf');
  });

  test('toggleFavorite updates local state', () async {
    when(() => mockFileDao.getAllFiles(sortBy: any(), ascending: any()))
        .thenAnswer((_) async => [TestData.sampleFile(id: 1)]);
    when(() => mockFileDao.toggleFavorite(1)).thenAnswer((_) async {});

    await container.read(fileBrowserProvider.future);
    await container.read(fileBrowserProvider.notifier).toggleFavorite(1);

    verify(() => mockFileDao.toggleFavorite(1)).called(1);
  });
});
```

### 10.2 Testing an AsyncNotifier

```dart
group('MergeToolProvider', () {
  test('emits processing states with progress', () async {
    final container = ProviderContainer(overrides: [
      mergePdfsUseCaseProvider.overrideWithValue(mockMergeUseCase),
      premiumStateProvider.overrideWith(() => FakePremiumNotifier()),
    ]);

    when(() => mockMergeUseCase.call(
      files: any(), onProgress: any(),
    )).thenAnswer((invocation) async {
      final onProgress = invocation.namedArguments[#onProgress] as Function;
      onProgress(0.5, 'Merging file 2 of 3...');
      return Result.success('/output.pdf');
    });

    final notifier = container.read(mergeToolProvider.notifier);
    notifier.selectFiles(['/a.pdf', '/b.pdf', '/c.pdf']);
    await notifier.merge();

    final state = container.read(mergeToolProvider);
    expect(state, isA<_Success>());
  });
});
```

---

## 11. ANTI-PATTERNS TO AVOID

### 11.1 Common Mistakes

| **❌ Anti-Pattern** | **✅ Correct Pattern** | **Why** |
|---|---|---|
| `ref.watch()` in callbacks/onPressed | `ref.read()` in callbacks | `watch` creates subscriptions; callbacks are one-shot |
| Storing `WidgetRef` in variables | Pass `ref` as parameter or use `ConsumerWidget` | `ref` may be invalid after widget dispose |
| Watching entire provider when needing one field | `ref.watch(provider.select((s) => s.field))` | Avoids unnecessary rebuilds |
| `StateProvider` for complex state | `NotifierProvider` with state class | StateProvider is for primitives only |
| Calling provider methods in `build()` | Call in `initState`, callbacks, or provider `build()` | `build()` runs on every rebuild – causes infinite loops |
| Creating providers inside widgets | Define providers at top level with `@riverpod` | Widget-scoped providers are anti-pattern |
| Using `ref.listen()` for UI updates | Use `ref.watch()` for UI; `ref.listen()` for side-effects only | `listen` doesn't trigger rebuilds |

### 11.2 Code Examples

```dart
// ❌ BAD: Watching everything, rebuilds on any change
Widget build(BuildContext context, WidgetRef ref) {
  final state = ref.watch(editorProvider(path));
  return Text('Tool: ${state.valueOrNull?.activeTool}');
}

// ✅ GOOD: Select only what this widget needs
Widget build(BuildContext context, WidgetRef ref) {
  final tool = ref.watch(
    editorProvider(path).select((s) => s.valueOrNull?.activeTool),
  );
  return Text('Tool: $tool');
}
```

```dart
// ❌ BAD: ref.watch in onPressed
ElevatedButton(
  onPressed: () {
    final notifier = ref.watch(mergeProvider.notifier); // WRONG
    notifier.merge();
  },
)

// ✅ GOOD: ref.read in onPressed
ElevatedButton(
  onPressed: () {
    ref.read(mergeProvider.notifier).merge(); // CORRECT
  },
)
```

---

## 12. STATE MANAGEMENT WORKFLOW DIAGRAMS

### 12.1 Provider Architecture Overview

```mermaid
graph TD
    subgraph Widgets["🖥️ Widget Layer"]
        HOME["HomeScreen"]
        BROWSER["FileBrowser"]
        VIEWER["PdfViewer"]
        EDITOR["PdfEditor"]
        TOOLS["ToolScreens"]
    end

    subgraph Providers["🔄 Provider Layer (44 providers)"]
        RECENT["recentFiles<br/>StreamProvider"]
        FILE_BROWSER["fileBrowser<br/>AsyncNotifier"]
        PDF_DOC["pdfDocument<br/>AsyncNotifier"]
        EDITOR_P["editor<br/>AsyncNotifier"]
        MERGE_P["mergeTool<br/>Notifier"]
        PREMIUM["premiumState<br/>AsyncNotifier"]
    end

    subgraph UseCases["⚙️ Use Case Layer"]
        OPEN_UC["OpenPdfUseCase"]
        SAVE_UC["SavePdfUseCase"]
        MERGE_UC["MergePdfsUseCase"]
        BOOKMARK_UC["AddBookmarkUseCase"]
    end

    subgraph Data["💾 Data Layer"]
        DB["AppDatabase<br/>(Drift/SQLCipher)"]
        HIVE["SettingsBox<br/>(Hive)"]
        FS["FileSystem"]
        ENGINE["PdfEngine<br/>(Syncfusion)"]
    end

    HOME -->|watch| RECENT
    BROWSER -->|watch| FILE_BROWSER
    VIEWER -->|watch| PDF_DOC
    EDITOR -->|watch| EDITOR_P
    TOOLS -->|watch| MERGE_P

    RECENT -->|stream| DB
    FILE_BROWSER -->|query| DB
    PDF_DOC -->|call| OPEN_UC
    EDITOR_P -->|call| SAVE_UC
    MERGE_P -->|call| MERGE_UC
    MERGE_P -->|check| PREMIUM

    OPEN_UC -->|read| FS
    OPEN_UC -->|parse| ENGINE
    SAVE_UC -->|write| FS
    MERGE_UC -->|process| ENGINE
    PREMIUM -->|query| DB

    style Widgets fill:#E3F2FD,stroke:#1565C0
    style Providers fill:#FFF3E0,stroke:#E65100
    style UseCases fill:#F3E5F5,stroke:#6A1B9A
    style Data fill:#E8F5E9,stroke:#2E7D32
```

### 12.2 State Transition: Tool Operation

```mermaid
stateDiagram-v2
    [*] --> Idle
    
    Idle --> Selecting : selectFiles()
    
    Selecting --> Selecting : addFile() / removeFile() / reorder()
    Selecting --> Processing : merge() / split() / compress()
    Selecting --> Failure : premiumGateBlocked
    
    Processing --> Processing : onProgress(0.5, "Merging...")
    Processing --> Success : operationComplete
    Processing --> Failure : operationFailed
    
    Success --> Idle : reset()
    Failure --> Idle : reset()
    Failure --> Selecting : retry()
    
    note right of Processing
      Shows ProgressOverlay
      with cancel button
    end note
    
    note right of Failure
      Shows ErrorStateWidget
      with retry option
    end note
```

### 12.3 Widget Rebuild Optimization

```mermaid
graph TD
    subgraph BadPattern["❌ Without select()"]
        WATCH_ALL["ref.watch(editorProvider)"] --> REBUILD_ALL["Rebuilds on ANY<br/>state change:<br/>tool, color, thickness,<br/>annotations, dirty, saving"]
    end

    subgraph GoodPattern["✅ With select()"]
        WATCH_TOOL["ref.watch(editor.select(<br/>  s => s.activeTool<br/>))"] --> REBUILD_TOOL["Rebuilds ONLY when<br/>activeTool changes"]
        WATCH_COLOR["ref.watch(editor.select(<br/>  s => s.toolConfig.color<br/>))"] --> REBUILD_COLOR["Rebuilds ONLY when<br/>color changes"]
        WATCH_DIRTY["ref.watch(editor.select(<br/>  s => s.isDirty<br/>))"] --> REBUILD_DIRTY["Rebuilds ONLY when<br/>dirty flag changes"]
    end

    style BadPattern fill:#FFCDD2,stroke:#B71C1C
    style GoodPattern fill:#C8E6C9,stroke:#2E7D32
```

### 12.4 Provider Lifecycle

```mermaid
graph TD
    subgraph AutoDispose["Auto-Dispose (default)"]
        CREATE1["Widget watches<br/>provider"] --> ACTIVE1["Provider ACTIVE<br/>holds state in memory"]
        ACTIVE1 --> UNWATCH["All watchers<br/>removed"]
        UNWATCH --> DISPOSE1["Provider DISPOSED<br/>ref.onDispose() called<br/>state garbage collected"]
        DISPOSE1 --> REWATCH["Widget watches<br/>again"]
        REWATCH --> REBUILD["Provider REBUILDS<br/>fresh state"]
    end

    subgraph KeepAlive["Keep Alive"]
        CREATE2["First access"] --> ACTIVE2["Provider ACTIVE<br/>state in memory<br/>FOREVER"]
        ACTIVE2 --> INVALIDATE["ref.invalidate()<br/>called"]
        INVALIDATE --> REBUILD2["Provider REBUILDS<br/>but stays alive"]
    end

    style DISPOSE1 fill:#FFF9C4,stroke:#F57F17
    style ACTIVE2 fill:#BBDEFB,stroke:#1565C0
```
