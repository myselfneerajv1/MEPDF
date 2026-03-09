# 🛡️ PDF PRO Editor – Error Handling Specification
## Complete Error Architecture – Extended Edition

**Version:** 7.1.0 | **Last Updated:** March 2026  
**Context:** Offline-first Flutter app | Clean Architecture | Riverpod state management  
**Source:** Synthesized from enhanced PRD, TAD, UI/UX, and CI/CD analysis documents

---

## 📋 TABLE OF CONTENTS
1. [Error Handling Philosophy](#1-error-handling-philosophy)
2. [Error Architecture Overview](#2-error-architecture-overview)
3. [Result Pattern – Core Foundation](#3-result-pattern--core-foundation)
4. [AppFailure Hierarchy – Complete Taxonomy](#4-appfailure-hierarchy--complete-taxonomy)
5. [Layer-by-Layer Error Strategy](#5-layer-by-layer-error-strategy)
6. [Error Recovery Matrix](#6-error-recovery-matrix)
7. [User-Facing Error UI](#7-user-facing-error-ui)
8. [Crash Prevention & Recovery](#8-crash-prevention--recovery)
9. [Logging & Diagnostics](#9-logging--diagnostics)
10. [Testing Error Paths](#10-testing-error-paths)
11. [Error Handling Workflow Diagrams](#11-error-handling-workflow-diagrams)

---

## 1. ERROR HANDLING PHILOSOPHY

### 1.1 Core Principles

| **Principle** | **Rule** | **Rationale** |
|---|---|---|
| **No silent failures** | Every error must be caught, logged, and surfaced | Silent failures cause data loss – unacceptable for a document editor |
| **No exceptions in domain layer** | Domain uses `Result<T>` pattern exclusively | Exceptions break type safety, Result forces explicit handling |
| **Graceful degradation** | App never crashes; it shows an error state and recovers | A crashed PDF editor = lost annotations = angry user |
| **User-actionable messages** | Every error tells the user **what happened** + **what they can do** | "Error 500" is useless. "Not enough storage. Free up 50 MB." is actionable |
| **Fail fast in development** | Assertions and `throw` in debug mode, `Result.failure` in release | Catch bugs early, handle gracefully in production |
| **Privacy-first logging** | Never log file names, paths, or document content | Offline-first privacy promise extends to crash reports |

### 1.2 Error vs Exception vs Failure

| **Term** | **Definition** | **Where Used** | **Example** |
|---|---|---|---|
| **Exception** | Dart runtime exception | Data layer only (caught internally) | `FileNotFoundException`, `FormatException` |
| **Failure** | Typed error object (`AppFailure`) | Domain + Presentation layers | `FileNotFoundFailure`, `PdfCorruptedFailure` |
| **Error** | Programming bug (should never happen) | Development only | `AssertionError`, `StateError` |
| **Result** | Wrapper: `Success<T>` or `Failure` | Cross-layer communication | `Result<PdfDocument>` |

---

## 2. ERROR ARCHITECTURE OVERVIEW

### 2.1 Error Flow Through Layers

```
┌──────────────────────────────────────────────────────────────────┐
│  PRESENTATION LAYER (Widgets + Riverpod Providers)               │
│  ┌───────────────────────────────────────────────────────┐       │
│  │ Provider watches Result → emits AsyncData or AsyncError │      │
│  │ Widget shows: Loading / Data / Error State              │      │
│  └───────────────────────────────────────────────────────┘       │
│         ▲ Result<T>                                              │
├──────────────────────────────────────────────────────────────────┤
│  DOMAIN LAYER (Use Cases)                                        │
│  ┌───────────────────────────────────────────────────────┐       │
│  │ UseCase receives Result from Repository                │       │
│  │ Can transform, combine, or add business validation     │       │
│  │ Returns Result<T> – NEVER throws                       │       │
│  └───────────────────────────────────────────────────────┘       │
│         ▲ Result<T>                                              │
├──────────────────────────────────────────────────────────────────┤
│  DATA LAYER (Repository Implementations)                         │
│  ┌───────────────────────────────────────────────────────┐       │
│  │ try/catch around ALL external calls                     │      │
│  │ Maps Exception → AppFailure                             │      │
│  │ Returns Result.success(data) or Result.failure(error)   │      │
│  └───────────────────────────────────────────────────────┘       │
│         ▲ throws Exception                                       │
├──────────────────────────────────────────────────────────────────┤
│  EXTERNAL (File System, Database, Camera, ML Kit, etc.)          │
│  ┌───────────────────────────────────────────────────────┐       │
│  │ Raw Dart/platform exceptions                            │      │
│  │ FileSystemException, SqliteException, PlatformException │      │
│  └───────────────────────────────────────────────────────┘       │
└──────────────────────────────────────────────────────────────────┘
```

### 2.2 Golden Rules

| **#** | **Rule** | **Violation Consequence** |
|---|---|---|
| 1 | Repository methods return `Future<Result<T>>`, NEVER `Future<T>` | Uncaught exception crashes the app |
| 2 | Use cases do NOT catch exceptions – they only work with `Result<T>` | Leaky abstraction, couples domain to data |
| 3 | Widgets handle ALL three states: `loading`, `data`, `error` | Blank screen or infinite spinner |
| 4 | Every `AppFailure` has `code`, `isRecoverable`, `getMessage()` | Missing error context for users and logs |
| 5 | `try/catch` exists ONLY in repositories and service implementations | Scattered catch blocks = unmaintainable |
| 6 | Global error boundary catches anything that slips through | Unhandled exception = crash |

---

## 3. RESULT PATTERN – CORE FOUNDATION

### 3.1 Implementation

```dart
/// Core Result type – used everywhere except presentation layer
/// Presentation layer uses Riverpod's AsyncValue instead
sealed class Result<T> {
  const Result();

  /// Factory constructors
  const factory Result.success(T data) = Success<T>;
  const factory Result.failure(AppFailure failure) = Failure<T>;

  /// Pattern matching
  R when<R>({
    required R Function(T data) success,
    required R Function(AppFailure failure) failure,
  });

  /// Transform success value
  Result<R> mapSuccess<R>(R Function(T data) transform) {
    return when(
      success: (data) => Result.success(transform(data)),
      failure: (error) => Result.failure(error),
    );
  }

  /// Transform failure
  Result<T> mapFailure(AppFailure Function(AppFailure failure) transform) {
    return when(
      success: (data) => Result.success(data),
      failure: (error) => Result.failure(transform(error)),
    );
  }

  /// Chain async operations (flatMap)
  Future<Result<R>> flatMap<R>(Future<Result<R>> Function(T data) transform) {
    return when(
      success: (data) => transform(data),
      failure: (error) => Future.value(Result.failure(error)),
    );
  }

  /// Get value or null
  T? get valueOrNull => when(success: (d) => d, failure: (_) => null);

  /// Get failure or null
  AppFailure? get failureOrNull => when(success: (_) => null, failure: (f) => f);

  /// Is success?
  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is Failure<T>;
}

final class Success<T> extends Result<T> {
  final T data;
  const Success(this.data);

  @override
  R when<R>({
    required R Function(T data) success,
    required R Function(AppFailure failure) failure,
  }) => success(data);
}

final class Failure<T> extends Result<T> {
  final AppFailure error;
  const Failure(this.error);

  @override
  R when<R>({
    required R Function(T data) success,
    required R Function(AppFailure failure) failure,
  }) => failure(error);
}
```

### 3.2 Usage Examples

```dart
// ─── Repository: catch exceptions, return Result ───
class PdfRepositoryImpl implements PdfRepository {
  @override
  Future<Result<PdfDocument>> open(String path) async {
    try {
      final file = File(path);
      if (!await file.exists()) {
        return const Result.failure(FileNotFoundFailure());
      }
      final bytes = await file.readAsBytes();
      final doc = PdfEngine.parse(bytes);
      return Result.success(doc);
    } on FileSystemException catch (e) {
      return Result.failure(FileAccessFailure(details: e.message));
    } on FormatException {
      return Result.failure(const PdfCorruptedFailure());
    } on OutOfMemoryError {
      return Result.failure(const InsufficientMemoryFailure());
    } catch (e, stack) {
      AppLogger.error('PdfRepository.open', e, stack);
      return Result.failure(UnknownFailure(originalError: e.toString()));
    }
  }
}

// ─── Use Case: work with Result, add business logic ───
class OpenPdfUseCase {
  final PdfRepository _repo;
  final FileRepository _fileRepo;
  
  Future<Result<PdfDocument>> call(String path) async {
    final result = await _repo.open(path);
    
    // Chain: if open succeeds, update last-opened timestamp
    return result.flatMap((doc) async {
      await _fileRepo.updateLastOpened(path);
      return Result.success(doc);
    });
  }
}

// ─── Provider: convert Result to AsyncValue for UI ───
@riverpod
class PdfDocument extends _$PdfDocument {
  @override
  FutureOr<PdfDocumentState> build(String filePath) async {
    final useCase = ref.read(openPdfUseCaseProvider);
    final result = await useCase.call(filePath);
    
    return result.when(
      success: (doc) => PdfDocumentState(document: doc),
      failure: (error) => throw error, // AsyncNotifier converts to AsyncError
    );
  }
}

// ─── Widget: handle all states ───
class PdfViewerPage extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pdfState = ref.watch(pdfDocumentProvider(filePath));
    
    return pdfState.when(
      loading: () => const PdfSkeletonLoader(),
      error: (error, _) => ErrorStateWidget(
        failure: error as AppFailure,
        onRetry: () => ref.invalidate(pdfDocumentProvider(filePath)),
      ),
      data: (state) => PdfViewerContent(document: state.document),
    );
  }
}
```

---

## 4. APPFAILURE HIERARCHY – COMPLETE TAXONOMY

### 4.1 Base Class

```dart
sealed class AppFailure implements Exception {
  const AppFailure();

  /// Unique error code for analytics (e.g., 'FILE_NOT_FOUND')
  String get code;

  /// Can the user retry this operation?
  bool get isRecoverable;

  /// User-facing localized message
  String getMessage(AppLocalizations l10n);

  /// Optional: technical details for logging (NEVER shown to user)
  String? get technicalDetails => null;
}
```

### 4.2 Complete Failure Catalog

#### 📁 File System Failures

| **Class** | **Code** | **Recoverable** | **User Message** | **Trigger** |
|---|---|---|---|---|
| `FileNotFoundFailure` | `FILE_NOT_FOUND` | ❌ | "This file was moved or deleted" | File deleted externally |
| `FileAccessDeniedFailure` | `FILE_ACCESS_DENIED` | ✅ | "Storage permission required" | Missing permission |
| `StorageFullFailure` | `STORAGE_FULL` | ✅ | "Not enough storage. Free up {X} MB" | Disk full |
| `FileInUseFailure` | `FILE_IN_USE` | ✅ | "File is being used by another app" | File lock |
| `FileReadFailure` | `FILE_READ_ERROR` | ✅ | "Could not read file. Try again" | I/O error |
| `FileWriteFailure` | `FILE_WRITE_ERROR` | ✅ | "Could not save file. Check storage" | I/O error on write |
| `FileTooLargeFailure` | `FILE_TOO_LARGE` | ❌ | "File is too large ({X} MB). Max: {Y} MB" | Exceeds limit |
| `InvalidFileTypeFailure` | `INVALID_FILE_TYPE` | ❌ | "This file type is not supported" | Non-PDF file |

#### 📄 PDF Operation Failures

| **Class** | **Code** | **Recoverable** | **User Message** | **Trigger** |
|---|---|---|---|---|
| `PdfCorruptedFailure` | `PDF_CORRUPTED` | ❌ | "This PDF appears to be damaged" | Parse failure |
| `PdfPasswordRequiredFailure` | `PDF_PASSWORD_REQUIRED` | ✅ | "This PDF is password protected" | Encrypted PDF |
| `PdfWrongPasswordFailure` | `PDF_WRONG_PASSWORD` | ✅ | "Incorrect password ({X} attempts left)" | Wrong password input |
| `PdfTooManyPagesFailure` | `PDF_TOO_MANY_PAGES` | ❌ | "PDF has too many pages ({X}). Max: {Y}" | Merge limit |
| `PdfRenderFailure` | `PDF_RENDER_ERROR` | ✅ | "Could not display this page. Try scrolling" | Render engine error |
| `PdfSaveFailure` | `PDF_SAVE_ERROR` | ✅ | "Could not save changes. Try again" | Save operation failed |
| `PdfMergeFailure` | `PDF_MERGE_ERROR` | ✅ | "Could not merge files. Try with fewer files" | Merge operation failed |
| `PdfSplitFailure` | `PDF_SPLIT_ERROR` | ✅ | "Could not split this PDF" | Split operation failed |
| `PdfCompressFailure` | `PDF_COMPRESS_ERROR` | ✅ | "Compression failed. File may already be optimized" | Compression failed |

#### 🔐 Security Failures

| **Class** | **Code** | **Recoverable** | **User Message** | **Trigger** |
|---|---|---|---|---|
| `AuthenticationFailedFailure` | `AUTH_FAILED` | ✅ | "Authentication failed. Try again" | Biometric failure |
| `AppLockedFailure` | `APP_LOCKED` | ❌ | "Too many attempts. Locked for {X}s" | 5 wrong PINs |
| `EncryptionFailure` | `ENCRYPTION_ERROR` | ✅ | "Could not protect this file" | Encryption error |
| `DecryptionFailure` | `DECRYPTION_ERROR` | ✅ | "Could not unlock this file" | Decryption error |
| `KeystoreFailure` | `KEYSTORE_ERROR` | ❌ | "Security system error. Restart app" | Android Keystore failure |

#### 📸 Camera & Scanner Failures

| **Class** | **Code** | **Recoverable** | **User Message** | **Trigger** |
|---|---|---|---|---|
| `CameraPermissionDeniedFailure` | `CAMERA_DENIED` | ✅ | "Camera permission required for scanning" | No camera permission |
| `CameraUnavailableFailure` | `CAMERA_UNAVAILABLE` | ❌ | "Camera is not available on this device" | No camera hardware |
| `CameraInitFailure` | `CAMERA_INIT_ERROR` | ✅ | "Could not start camera. Close other camera apps" | Camera in use |
| `ScanProcessingFailure` | `SCAN_PROCESS_ERROR` | ✅ | "Could not process scan. Try again" | Image processing error |

#### 🔤 OCR Failures

| **Class** | **Code** | **Recoverable** | **User Message** | **Trigger** |
|---|---|---|---|---|
| `OcrModelNotLoadedFailure` | `OCR_MODEL_MISSING` | ✅ | "Text recognition is loading. Please wait" | ML Kit model downloading |
| `OcrProcessingFailure` | `OCR_PROCESS_ERROR` | ✅ | "Could not recognize text. Try a clearer image" | ML Kit processing error |
| `OcrNoTextFoundFailure` | `OCR_NO_TEXT` | ❌ | "No text found in this image" | Empty OCR result |

#### ⚙️ Operation Failures

| **Class** | **Code** | **Recoverable** | **User Message** | **Trigger** |
|---|---|---|---|---|
| `OperationCancelledFailure` | `OP_CANCELLED` | ❌ | "Operation cancelled" | User cancelled |
| `OperationTimeoutFailure` | `OP_TIMEOUT` | ✅ | "Operation took too long. Try a smaller file" | Isolate timeout (30s) |
| `InsufficientMemoryFailure` | `OUT_OF_MEMORY` | ✅ | "Not enough memory. Close other apps" | OOM in isolate |
| `IsolateFailure` | `ISOLATE_ERROR` | ✅ | "Processing failed. Try again" | Isolate crash |
| `ConcurrencyLimitFailure` | `CONCURRENCY_LIMIT` | ✅ | "Too many operations. Please wait" | Isolate pool full |

#### 💎 Premium & Monetization Failures

| **Class** | **Code** | **Recoverable** | **User Message** | **Trigger** |
|---|---|---|---|---|
| `FreeTierLimitFailure` | `FREE_LIMIT` | ✅ | "Daily limit reached ({X}/{Y} operations)" | Daily op limit hit |
| `PurchaseFailedFailure` | `PURCHASE_FAILED` | ✅ | "Purchase could not be completed" | Google Play billing error |
| `PurchaseVerifyFailure` | `PURCHASE_VERIFY` | ✅ | "Could not verify purchase. Restart app" | Receipt verification fail |
| `AdLoadFailure` | `AD_LOAD_ERROR` | ✅ | "Could not load reward. Try again later" | Ad network error |
| `SubscriptionExpiredFailure` | `SUB_EXPIRED` | ❌ | "Your subscription has expired" | Sub not renewed |

#### 🗄️ Database Failures

| **Class** | **Code** | **Recoverable** | **User Message** | **Trigger** |
|---|---|---|---|---|
| `DatabaseCorruptedFailure` | `DB_CORRUPTED` | ✅ | "App data is damaged. Resetting settings..." | SQLite corruption |
| `DatabaseMigrationFailure` | `DB_MIGRATION` | ❌ | "Update failed. Please reinstall the app" | Schema migration error |
| `DatabaseWriteFailure` | `DB_WRITE_ERROR` | ✅ | "Could not save. Try again" | Insert/update failed |

#### 🌐 Network Failures (Send to PC only)

| **Class** | **Code** | **Recoverable** | **User Message** | **Trigger** |
|---|---|---|---|---|
| `WiFiNotConnectedFailure` | `WIFI_OFF` | ✅ | "Connect to Wi-Fi to use Send to PC" | No WiFi |
| `ServerStartFailure` | `SERVER_START` | ✅ | "Could not start transfer server" | Port binding failed |
| `TransferFailure` | `TRANSFER_ERROR` | ✅ | "Transfer interrupted. Try again" | Connection lost |

#### ❓ Unknown / Catch-All

| **Class** | **Code** | **Recoverable** | **User Message** | **Trigger** |
|---|---|---|---|---|
| `UnknownFailure` | `UNKNOWN` | ✅ | "Something went wrong. Try again" | Unexpected exception |

---

## 5. LAYER-BY-LAYER ERROR STRATEGY

### 5.1 Data Layer (Repositories)

```dart
/// Repository exception-to-failure mapping template
abstract class SafeRepository {
  /// Wraps any async operation with standardized error handling
  Future<Result<T>> safeCall<T>(Future<T> Function() operation) async {
    try {
      final result = await operation();
      return Result.success(result);
    } on FileSystemException catch (e) {
      return Result.failure(_mapFileException(e));
    } on FormatException {
      return Result.failure(const PdfCorruptedFailure());
    } on SqliteException catch (e) {
      return Result.failure(_mapDatabaseException(e));
    } on PlatformException catch (e) {
      return Result.failure(_mapPlatformException(e));
    } on TimeoutException {
      return Result.failure(const OperationTimeoutFailure());
    } on OutOfMemoryError {
      return Result.failure(const InsufficientMemoryFailure());
    } catch (e, stack) {
      AppLogger.error('SafeRepository.safeCall', e, stack);
      return Result.failure(UnknownFailure(originalError: e.toString()));
    }
  }

  AppFailure _mapFileException(FileSystemException e) {
    if (e.osError?.errorCode == 2) return const FileNotFoundFailure();
    if (e.osError?.errorCode == 13) return const FileAccessDeniedFailure();
    if (e.osError?.errorCode == 28) return const StorageFullFailure();
    return FileReadFailure(details: e.message);
  }

  AppFailure _mapDatabaseException(SqliteException e) {
    if (e.resultCode == 11) return const DatabaseCorruptedFailure();
    return DatabaseWriteFailure(details: e.message);
  }

  AppFailure _mapPlatformException(PlatformException e) {
    if (e.code == 'PERMISSION_DENIED') return const FileAccessDeniedFailure();
    if (e.code == 'CAMERA_UNAVAILABLE') return const CameraUnavailableFailure();
    return UnknownFailure(originalError: e.message ?? 'Platform error');
  }
}
```

### 5.2 Domain Layer (Use Cases)

```dart
/// Use cases only work with Result<T>, never throw
class MergePdfsUseCase {
  final PdfRepository _pdfRepo;
  final PremiumService _premiumService;

  Future<Result<String>> call(List<String> filePaths) async {
    // Business validation (returns Failure, doesn't throw)
    if (filePaths.length < 2) {
      return const Result.failure(
        ValidationFailure(message: 'Select at least 2 files to merge'),
      );
    }
    if (filePaths.length > 20) {
      return const Result.failure(
        PdfTooManyPagesFailure(count: filePaths.length, maxAllowed: 20),
      );
    }

    // Premium check
    if (!await _premiumService.canPerformOperation('merge')) {
      return const Result.failure(FreeTierLimitFailure());
    }

    // Delegate to repository
    return _pdfRepo.merge(filePaths);
  }
}
```

### 5.3 Presentation Layer (Providers + Widgets)

```dart
/// Provider: converts Result → AsyncValue
@riverpod
class MergePdfs extends _$MergePdfs {
  @override
  FutureOr<MergeState> build() => const MergeState.idle();

  Future<void> merge(List<String> files) async {
    state = const AsyncLoading();
    
    final useCase = ref.read(mergePdfsUseCaseProvider);
    final result = await useCase.call(files);

    state = result.when(
      success: (path) => AsyncData(MergeState.success(outputPath: path)),
      failure: (error) {
        // Log for Crashlytics
        AppLogger.failure('MergePdfs', error);
        return AsyncError(error, StackTrace.current);
      },
    );
  }
}

/// Widget: handles all three states with user-actionable UI
class MergePage extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mergeState = ref.watch(mergePdfsProvider);
    
    return mergeState.when(
      loading: () => const ProcessingOverlay(
        message: 'Merging PDFs...',
        showCancel: true,
      ),
      error: (error, _) => _buildErrorState(context, ref, error),
      data: (state) => switch (state) {
        MergeIdle() => const MergeFileSelector(),
        MergeSuccess(:final outputPath) => MergeSuccessView(path: outputPath),
      },
    );
  }

  Widget _buildErrorState(BuildContext context, WidgetRef ref, Object error) {
    final failure = error is AppFailure ? error : const UnknownFailure();
    final l10n = AppLocalizations.of(context);
    
    return ErrorStateWidget(
      icon: _iconForFailure(failure),
      message: failure.getMessage(l10n),
      showRetry: failure.isRecoverable,
      onRetry: failure.isRecoverable
          ? () => ref.invalidate(mergePdfsProvider)
          : null,
      secondaryAction: failure is FreeTierLimitFailure
          ? TextButton(
              onPressed: () => context.push('/premium'),
              child: const Text('Go Premium'),
            )
          : null,
    );
  }
}
```

---

## 6. ERROR RECOVERY MATRIX

### 6.1 Automatic Recovery

| **Failure** | **Auto-Recovery Action** | **Delay** | **Max Attempts** |
|---|---|---|---|
| `FileNotFoundFailure` | Remove from recent files list | Immediate | 1 |
| `AdLoadFailure` | Exponential backoff retry | 1s → 2s → 4s | 3 |
| `DatabaseCorruptedFailure` | Delete and recreate database | Immediate | 1 |
| `OperationTimeoutFailure` | Cancel isolate, free resources | Immediate | 1 |
| `OcrModelNotLoadedFailure` | Wait for ML Kit model download | 500ms poll | 60 (30s total) |
| `CameraInitFailure` | Re-attempt camera initialization | 1s | 2 |

### 6.2 User-Prompted Recovery

| **Failure** | **Primary Action** | **Secondary Action** |
|---|---|---|
| `FileAccessDeniedFailure` | "Grant Permission" → open settings | "Cancel" |
| `StorageFullFailure` | "Free Space" → system storage manager | "Cancel" |
| `PdfPasswordRequiredFailure` | Password input dialog | "Cancel" → go back |
| `PdfWrongPasswordFailure` | Re-show password dialog + attempt count | "Cancel" |
| `FreeTierLimitFailure` | "Watch Ad" (+1 operation) | "Go Premium" |
| `PurchaseFailedFailure` | "Try Again" | "Cancel" |
| `WiFiNotConnectedFailure` | "Open Wi-Fi Settings" | "Cancel" |

### 6.3 Non-Recoverable (Show Info Only)

| **Failure** | **Message** | **Action** |
|---|---|---|
| `PdfCorruptedFailure` | "This PDF is damaged" | "Choose Another File" (navigate back) |
| `InvalidFileTypeFailure` | "This file type is not supported" | "Go Back" |
| `CameraUnavailableFailure` | "No camera on this device" | "Go Back" |
| `DatabaseMigrationFailure` | "Please reinstall the app" | "Open Play Store" |

---

## 7. USER-FACING ERROR UI

### 7.1 Error Display Types

| **Type** | **When** | **Component** | **Duration** |
|---|---|---|---|
| **Inline Error State** | Full-screen async failed | `ErrorStateWidget` | Until retry/navigate |
| **SnackBar** | Non-critical, brief | `AppSnackBar.error()` | 4 seconds + undo |
| **Dialog** | Requires decision (save/discard) | `ErrorDialog` | Until user action |
| **Banner** | Persistent warning (low storage) | `WarningBanner` | Until condition resolves |
| **Toast** | Informational (file removed from list) | `AppToast` | 2 seconds |

### 7.2 ErrorStateWidget Specification

```
┌─────────────────────────────────────┐
│                                     │
│         ┌─────────────┐             │
│         │  ⚠️ (56dp)  │             │
│         └─────────────┘             │
│                                     │
│     This PDF appears damaged        │  ← titleMedium, textPrimary
│                                     │
│     The file may have been           │  ← bodyMedium, textSecondary
│     corrupted during download.       │
│     Try downloading it again.        │
│                                     │
│     ┌──────────────────────┐        │
│     │    Choose Another    │        │  ← PrimaryButton (if recoverable)
│     └──────────────────────┘        │
│                                     │
│     ┌──────────────────────┐        │
│     │      Go Back         │        │  ← SecondaryButton
│     └──────────────────────┘        │
│                                     │
└─────────────────────────────────────┘
```

### 7.3 Snackbar Patterns

```dart
// Success
AppSnackBar.success(context, 'File saved successfully');

// Error (with retry)
AppSnackBar.error(
  context,
  'Could not save file',
  action: SnackBarAction(label: 'Retry', onPressed: onRetry),
);

// Warning (persistent)
AppSnackBar.warning(context, 'Low storage. Free up space to continue.');

// Info (with undo)
AppSnackBar.info(
  context,
  'File moved to recycle bin',
  action: SnackBarAction(label: 'Undo', onPressed: onUndo),
);
```

---

## 8. CRASH PREVENTION & RECOVERY

### 8.1 Global Error Boundary

```dart
void main() async {
  // Zone-level error boundary – catches ALL unhandled async errors
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();
    
    // Flutter framework errors (widget build, layout, paint)
    FlutterError.onError = (details) {
      FlutterError.presentError(details); // Debug: show red screen
      if (kReleaseMode) {
        FirebaseCrashlytics.instance.recordFlutterFatalError(details);
      }
    };

    // Platform dispatcher errors (Dart VM)
    PlatformDispatcher.instance.onError = (error, stack) {
      if (kReleaseMode) {
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      }
      return true; // Prevents app termination
    };

    await _initializeApp();
    runApp(const ProviderScope(child: PdfProApp()));
  }, (error, stack) {
    // Catch-all for any uncaught zone error
    if (kReleaseMode) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    }
  });
}
```

### 8.2 Auto-Save & Recovery

| **Feature** | **Mechanism** | **Frequency** | **Storage** |
|---|---|---|---|
| Editor auto-save | Save annotation state to temp file | 30s after last edit + on `inactive` lifecycle | `cacheDir/editor_backup/` |
| Reading position | Save page + scroll offset | On page change + on `inactive` | Drift database |
| Merge progress | Save successfully merged intermediate file | After each file merged | `cacheDir/merge_temp/` |
| Crash recovery | Check for backup files on launch | App startup | Cache directory |

### 8.3 Recovery on Next Launch

```dart
class CrashRecoveryService {
  Future<CrashRecoveryResult> checkForRecovery() async {
    final backupDir = Directory('${cacheDir}/editor_backup');
    if (!await backupDir.exists()) return CrashRecoveryResult.none;

    final backups = await backupDir.list().toList();
    if (backups.isEmpty) return CrashRecoveryResult.none;

    // Found backup from previous session
    return CrashRecoveryResult.found(
      filePath: backups.first.path,
      timestamp: await backups.first.stat().then((s) => s.modified),
    );
  }
}

// On launch, show recovery dialog if backup found
// "We found unsaved changes from your last session. Restore?"
// [Restore] [Discard]
```

### 8.4 Temp File Cleanup

```dart
class TempFileCleanupService {
  /// Called on every app launch
  Future<void> cleanupStaleFiles() async {
    final cacheDir = await getTemporaryDirectory();
    final now = DateTime.now();

    await for (final entity in cacheDir.list(recursive: true)) {
      if (entity is File) {
        final stat = await entity.stat();
        final age = now.difference(stat.modified);

        // Delete temp files older than 24 hours
        if (age.inHours > 24) {
          await entity.delete();
          AppLogger.info('Cleaned up stale temp file: ${entity.path}');
        }
      }
    }
  }
}
```

---

## 9. LOGGING & DIAGNOSTICS

### 9.1 Logger Architecture

```dart
enum LogLevel { verbose, debug, info, warning, error, fatal }

class AppLogger {
  static LogLevel _minLevel = kReleaseMode ? LogLevel.error : LogLevel.verbose;

  static void verbose(String message) => _log(LogLevel.verbose, message);
  static void debug(String message) => _log(LogLevel.debug, message);
  static void info(String message) => _log(LogLevel.info, message);
  static void warning(String message) => _log(LogLevel.warning, message);

  static void error(String context, Object error, [StackTrace? stack]) {
    _log(LogLevel.error, '[$context] $error');
    if (kReleaseMode) {
      FirebaseCrashlytics.instance.recordError(error, stack);
    }
  }

  static void failure(String context, AppFailure failure) {
    _log(LogLevel.warning, '[$context] ${failure.code}: ${failure.technicalDetails}');
    if (kReleaseMode) {
      FirebaseCrashlytics.instance.log('$context: ${failure.code}');
    }
  }

  static void performance(String message) {
    _log(LogLevel.info, '[PERF] $message');
  }

  static void _log(LogLevel level, String message) {
    if (level.index < _minLevel.index) return;
    final prefix = level.name.toUpperCase().padRight(7);
    final time = DateTime.now().toIso8601String().substring(11, 23);
    // PRIVACY: Never log file paths, names, or content
    debugPrint('$time $prefix $message');
  }
}
```

### 9.2 What to Log vs What NOT to Log

| **✅ Log** | **❌ NEVER Log** |
|---|---|
| Error codes (`FILE_NOT_FOUND`) | File names or paths |
| Operation durations (ms) | File content or text |
| Feature usage counts | User PINs or passwords |
| Device tier (low/med/high) | GPS or location data |
| App version, Flutter version | Personal document metadata |
| Failure recovery actions | Clipboard contents |

---

## 10. TESTING ERROR PATHS

### 10.1 What to Test

| **Priority** | **Test** | **Count** | **Example** |
|---|---|---|---|
| 🔴 P0 | `Result` success/failure creation | 5 | `Result.success(data).isSuccess == true` |
| 🔴 P0 | `Result` chaining (`mapSuccess`, `flatMap`) | 5 | Chaining two operations |
| 🔴 P0 | Repository exception mapping | 10 | `FileNotFoundException → FileNotFoundFailure` |
| 🔴 P0 | Use case validation failures | 5 | `merge([]) → ValidationFailure` |
| 🟡 P1 | Provider error state emission | 5 | Provider emits `AsyncError` on failure |
| 🟡 P1 | Auto-recovery (ad retry, file cleanup) | 3 | Ad retry with backoff |
| 🟡 P1 | Crash recovery service | 3 | Find + restore backup file |
| **Total** | | **36 tests** | |

### 10.2 Test Helpers

```dart
// test/helpers/failure_factories.dart
class FailureFactories {
  static FileNotFoundFailure fileNotFound() => const FileNotFoundFailure();
  static StorageFullFailure storageFull({int needed = 50}) =>
      StorageFullFailure(neededMB: needed);
  static PdfCorruptedFailure pdfCorrupted() => const PdfCorruptedFailure();
  static FreeTierLimitFailure freeLimit() => const FreeTierLimitFailure();
}

// test/helpers/result_matchers.dart
Matcher isSuccess<T>() => isA<Success<T>>();
Matcher isFailure<T>() => isA<Failure<T>>();
Matcher isFailureWithCode(String code) => predicate<Result>(
  (r) => r.failureOrNull?.code == code,
  'is failure with code $code',
);
```

---

## 11. ERROR HANDLING WORKFLOW DIAGRAMS

### 11.1 Complete Error Flow Pipeline

```mermaid
graph TD
    OP["Operation<br/>(open PDF, merge, save)"] --> REPO["Repository<br/>try/catch"]

    REPO -->|FileNotFoundException| F1["FileNotFoundFailure"]
    REPO -->|FormatException| F2["PdfCorruptedFailure"]
    REPO -->|FileSystemException| F3["StorageFullFailure<br/>FileAccessDeniedFailure"]
    REPO -->|PlatformException| F4["CameraUnavailableFailure<br/>PermissionDeniedFailure"]
    REPO -->|TimeoutException| F5["OperationTimeoutFailure"]
    REPO -->|OutOfMemoryError| F6["InsufficientMemoryFailure"]
    REPO -->|Unknown catch| F7["UnknownFailure"]
    REPO -->|Success| OK["Result.success(data)"]

    F1 & F2 & F3 & F4 & F5 & F6 & F7 --> RESULT["Result.failure(error)"]

    RESULT --> USECASE["Use Case<br/>receives Result"]
    OK --> USECASE

    USECASE --> PROVIDER["Riverpod Provider"]
    PROVIDER -->|Success| ASYNC_DATA["AsyncData(state)"]
    PROVIDER -->|Failure| ASYNC_ERR["AsyncError(failure)"]

    ASYNC_DATA --> WIDGET_OK["✅ Show content"]
    ASYNC_ERR --> RECOVER{"Recoverable?"}

    RECOVER -->|Yes| RETRY_UI["Show retry button<br/>+ error message"]
    RECOVER -->|No| INFO_UI["Show info<br/>+ navigate back"]

    ASYNC_ERR --> LOG["Log to<br/>Crashlytics"]

    style OK fill:#C8E6C9,stroke:#2E7D32
    style RESULT fill:#FFCDD2,stroke:#B71C1C
    style RETRY_UI fill:#FFF9C4,stroke:#F57F17
    style INFO_UI fill:#FFCDD2,stroke:#B71C1C
```

### 11.2 Auto-Save & Crash Recovery

```mermaid
graph TD
    subgraph NormalOp["Normal Operation"]
        EDIT["User edits PDF"] --> TIMER["Change detected<br/>Start 30s timer"]
        TIMER -->|30s no changes| SAVE["Auto-save to<br/>cache/editor_backup/"]
        EDIT -->|New edit| TIMER

        LIFECYCLE["App goes to<br/>background"] --> FORCE_SAVE["Immediate<br/>auto-save"]
    end

    subgraph CrashRecovery["Next App Launch"]
        LAUNCH["App starts"] --> CHECK{"Backup files<br/>exist?"}
        CHECK -->|No| NORMAL["Normal launch"]
        CHECK -->|Yes| DIALOG["Show recovery dialog"]
        DIALOG -->|Restore| RESTORE["Load backup<br/>Open editor"]
        DIALOG -->|Discard| DELETE["Delete backup<br/>Normal launch"]
    end

    subgraph Cleanup["Temp File Cleanup"]
        LAUNCH --> SCAN["Scan cache dir"]
        SCAN --> AGE{"> 24 hours old?"}
        AGE -->|Yes| REMOVE["Delete file"]
        AGE -->|No| KEEP["Keep file"]
    end

    style SAVE fill:#C8E6C9,stroke:#2E7D32
    style RESTORE fill:#E3F2FD,stroke:#1565C0
    style DELETE fill:#FFCDD2,stroke:#B71C1C
```

### 11.3 Premium Gate Error Flow

```mermaid
graph TD
    ACTION["User triggers<br/>premium operation"] --> CHECK{"Premium<br/>subscriber?"}

    CHECK -->|Yes| EXECUTE["Execute<br/>operation"]
    CHECK -->|No| LIMIT{"Daily limit<br/>remaining?"}

    LIMIT -->|"> 0"| EXECUTE
    LIMIT -->|"= 0"| GATE["FreeTierLimitFailure"]

    GATE --> OPTIONS["Show Premium Gate"]
    OPTIONS --> AD["Watch Rewarded Ad"]
    OPTIONS --> BUY["Go Premium"]
    OPTIONS --> CLOSE["Close"]

    AD --> AD_LOAD{"Ad loads?"}
    AD_LOAD -->|Yes| AD_WATCH["User watches ad"]
    AD_WATCH --> GRANT["+1 operation"]
    GRANT --> EXECUTE

    AD_LOAD -->|No| AD_FAIL["AdLoadFailure"]
    AD_FAIL --> RETRY["Retry with<br/>backoff"]
    RETRY -->|"Attempt ≤ 3"| AD_LOAD
    RETRY -->|"Attempt > 3"| AD_UNAVAIL["'Ad unavailable.<br/>Try later'"]

    BUY --> PAYWALL["Show Paywall"]
    PAYWALL --> PURCHASE{"Purchase<br/>succeeds?"}
    PURCHASE -->|Yes| ACTIVATE["Activate Premium"]
    ACTIVATE --> EXECUTE
    PURCHASE -->|No| PURCHASE_FAIL["PurchaseFailedFailure"]
    PURCHASE_FAIL --> RETRY_PAY["'Try Again' button"]

    style EXECUTE fill:#C8E6C9,stroke:#2E7D32
    style GATE fill:#FFCDD2,stroke:#B71C1C
    style AD_UNAVAIL fill:#FFCDD2,stroke:#B71C1C
    style ACTIVATE fill:#C8E6C9,stroke:#2E7D32
```

### 11.4 Exception-to-Failure Mapping Decision Tree

```mermaid
graph TD
    EX["Exception caught<br/>in Repository"] --> TYPE{"Exception type?"}

    TYPE -->|FileSystemException| FS_CODE{"OS error code?"}
    FS_CODE -->|"2 (ENOENT)"| F_NOT_FOUND["FileNotFoundFailure"]
    FS_CODE -->|"13 (EACCES)"| F_DENIED["FileAccessDeniedFailure"]
    FS_CODE -->|"28 (ENOSPC)"| F_FULL["StorageFullFailure"]
    FS_CODE -->|Other| F_READ["FileReadFailure"]

    TYPE -->|FormatException| F_CORRUPT["PdfCorruptedFailure"]

    TYPE -->|SqliteException| DB_CODE{"Result code?"}
    DB_CODE -->|"11 (CORRUPT)"| F_DB_CORRUPT["DatabaseCorruptedFailure"]
    DB_CODE -->|Other| F_DB_WRITE["DatabaseWriteFailure"]

    TYPE -->|PlatformException| P_CODE{"Platform code?"}
    P_CODE -->|PERMISSION_DENIED| F_PERM["FileAccessDeniedFailure"]
    P_CODE -->|CAMERA_UNAVAILABLE| F_CAM["CameraUnavailableFailure"]
    P_CODE -->|Other| F_UNKNOWN["UnknownFailure"]

    TYPE -->|TimeoutException| F_TIMEOUT["OperationTimeoutFailure"]
    TYPE -->|OutOfMemoryError| F_OOM["InsufficientMemoryFailure"]
    TYPE -->|Other| F_UNKNOWN

    style F_NOT_FOUND fill:#FFCDD2
    style F_CORRUPT fill:#FFCDD2
    style F_UNKNOWN fill:#FFE0B2
    style F_FULL fill:#FFCDD2
```
