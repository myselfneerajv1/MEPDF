# 🧪 PDF PRO Editor – Testing Strategy & Design Specification
## Complete Testing Architecture – Extended Edition

**Version:** 7.1.0 | **Last Updated:** March 2026  
**Context:** Offline-first Flutter app | Riverpod state | Clean Architecture | Solo developer  
**Source:** Synthesized from enhanced PRD, TAD, UI/UX, CI/CD, error handling, performance, and security documents

---

## 📋 TABLE OF CONTENTS
1. [Testing Philosophy & Strategy](#1-testing-philosophy--strategy)
2. [Test Pyramid & Coverage Targets](#2-test-pyramid--coverage-targets)
3. [Testing Infrastructure](#3-testing-infrastructure)
4. [Unit Testing](#4-unit-testing)
5. [Widget Testing](#5-widget-testing)
6. [Integration Testing](#6-integration-testing)
7. [Security Testing](#7-security-testing)
8. [Performance Testing](#8-performance-testing)
9. [Accessibility Testing](#9-accessibility-testing)
10. [Regression & Smoke Testing](#10-regression--smoke-testing)
11. [Test Data & Fixtures](#11-test-data--fixtures)
12. [CI Integration & Quality Gates](#12-ci-integration--quality-gates)
13. [Testing Roadmap & Phased Plan](#13-testing-roadmap--phased-plan)
14. [Testing Workflow Diagrams](#14-testing-workflow-diagrams)

---

## 1. TESTING PHILOSOPHY & STRATEGY

### 1.1 Core Principles

| **Principle** | **Rule** | **Rationale** |
|---|---|---|
| **Test the contract, not the implementation** | Test public API and behavior, not private methods | Allows refactoring without rewriting tests |
| **Prioritize critical paths** | Test what can lose data or revenue first | Solo dev with limited time – every test must earn its place |
| **Fast feedback loop** | Unit tests < 10s total, full suite < 2 min | Slow tests get skipped; skipped tests find zero bugs |
| **No flaky tests** | Zero tolerance for intermittent failures | Flaky tests erode trust in the entire suite |
| **Test error paths equally** | Every `Result.failure()` path has a corresponding test | Errors happen in production – untested errors crash the app |
| **Realistic test data** | Use actual PDF files, real image fixtures | Testing with empty mocks misses real-world edge cases |

### 1.2 What NOT to Test (Solo Dev Constraints)

| **Skip** | **Why** |
|---|---|
| Golden tests (pixel-perfect screenshots) | Fragile across Flutter versions, OS versions, and CI runners |
| End-to-end on real device in CI | Requires device farm ($$$), too slow for every PR |
| 100% code coverage | Diminishing returns past 80%; focus on critical paths |
| UI animation timing | Animations are visual – test behavior, not frame timing |
| Third-party package internals | Syncfusion, ML Kit – trust their tests, test YOUR integration |

---

## 2. TEST PYRAMID & COVERAGE TARGETS

### 2.1 Test Pyramid

```
                    ╱╲
                   ╱  ╲
                  ╱ E2E ╲         5 tests (Manual smoke tests)
                 ╱--------╲
                ╱Integration╲     15 tests (Multi-layer flows)
               ╱--------------╲
              ╱  Widget Tests   ╲  25 tests (Component behavior)
             ╱--------------------╲
            ╱    Unit Tests        ╲ 80 tests (Logic, repos, use cases)
           ╱________________________╲
```

### 2.2 Coverage Targets by Phase

| **Phase** | **Target** | **Focus Area** | **Timeline** |
|---|---|---|---|
| Sprint 1-3 (MVP Core) | **50%** | Result pattern, repositories, use cases | Days 1-50 |
| Sprint 4-5 (Tools) | **60%** | Merge, split, compress, convert operations | Days 51-85 |
| Sprint 6-7 (Polish) | **65%** | Security, premium, edge cases | Days 86-120 |
| Post-Launch Month 1 | **70%** | Regression, bug-fix coverage | Days 121-150 |
| Post-Launch Month 2 | **75%** | Widget tests, integration | Days 151-180 |
| Steady State | **80%** | Maintain and grow | Day 181+ |

### 2.3 Coverage by Layer

| **Layer** | **MVP Target** | **Steady State** | **What to Cover** |
|---|---|---|---|
| `core/errors/` | **95%** | 95% | Result, AppFailure – foundation of everything |
| `core/utils/` | **80%** | 90% | File utils, string extensions, validators |
| `services/` | **70%** | 85% | PDF engine wrapper, encryption, file system |
| `features/*/domain/` | **80%** | 90% | Use cases, entities, repository contracts |
| `features/*/data/` | **70%** | 85% | Repository implementations, exception mapping |
| `features/*/presentation/` | **40%** | 60% | Provider logic (not widget UI) |
| **Overall** | **60%** | **80%** | Weighted average |

---

## 3. TESTING INFRASTRUCTURE

### 3.1 Test Dependencies

```yaml
# pubspec.yaml → dev_dependencies
dev_dependencies:
  flutter_test:
    sdk: flutter
  
  # Mocking
  mocktail: ^1.0.3           # Modern mocking (no codegen)
  
  # Riverpod testing
  riverpod: ^2.5.1            # ProviderContainer for testing
  
  # Drift testing
  drift: ^2.14.0              # In-memory database for tests
  
  # File system mocking
  file: ^7.0.0                # Cross-platform file system mock
  
  # Fake async (timers, futures)
  fake_async: ^1.3.1          # Control time in tests
  
  # Test coverage
  coverage: ^1.7.2            # Coverage report generation
```

### 3.2 Test Directory Structure

```
test/
├── core/                           # Core layer tests
│   ├── errors/
│   │   ├── result_test.dart             # Result success/failure/chaining
│   │   └── app_failure_test.dart        # All failure types, messages, codes
│   ├── utils/
│   │   ├── file_utils_test.dart         # Path manipulation, validation
│   │   ├── size_formatter_test.dart     # File size formatting
│   │   └── date_formatter_test.dart     # Relative date formatting
│   └── extensions/
│       └── string_extensions_test.dart  # Truncate, capitalize, sanitize
│
├── services/                       # Service layer tests
│   ├── pdf_engine_test.dart             # Syncfusion wrapper
│   ├── file_system_service_test.dart    # File CRUD operations
│   ├── security_service_test.dart       # Encryption, PIN hashing
│   ├── database_service_test.dart       # Drift queries
│   └── iap_service_test.dart            # Premium verification
│
├── features/                       # Feature-specific tests
│   ├── file_browser/
│   │   ├── data/
│   │   │   └── file_repository_impl_test.dart
│   │   ├── domain/
│   │   │   ├── get_recent_files_usecase_test.dart
│   │   │   ├── search_files_usecase_test.dart
│   │   │   └── delete_file_usecase_test.dart
│   │   └── presentation/
│   │       └── file_browser_provider_test.dart
│   │
│   ├── pdf_viewer/
│   │   ├── data/
│   │   │   └── pdf_repository_impl_test.dart
│   │   ├── domain/
│   │   │   ├── open_pdf_usecase_test.dart
│   │   │   └── add_bookmark_usecase_test.dart
│   │   └── presentation/
│   │       └── pdf_document_provider_test.dart
│   │
│   ├── pdf_editor/
│   │   ├── domain/
│   │   │   ├── add_annotation_usecase_test.dart
│   │   │   └── save_pdf_usecase_test.dart
│   │   └── presentation/
│   │       ├── editor_provider_test.dart
│   │       └── undo_redo_provider_test.dart
│   │
│   ├── tools/
│   │   ├── merge/
│   │   │   ├── domain/merge_pdfs_usecase_test.dart
│   │   │   └── presentation/merge_provider_test.dart
│   │   ├── split/
│   │   │   └── domain/split_pdf_usecase_test.dart
│   │   ├── compress/
│   │   │   └── domain/compress_pdf_usecase_test.dart
│   │   └── convert/
│   │       └── domain/image_to_pdf_usecase_test.dart
│   │
│   ├── security/
│   │   ├── domain/
│   │   │   ├── add_password_usecase_test.dart
│   │   │   └── remove_password_usecase_test.dart
│   │   └── presentation/
│   │       └── app_lock_provider_test.dart
│   │
│   └── premium/
│       ├── domain/
│       │   └── check_premium_usecase_test.dart
│       └── presentation/
│           └── premium_gate_provider_test.dart
│
├── integration/                    # Cross-layer integration tests
│   ├── open_and_read_pdf_test.dart
│   ├── edit_and_save_pdf_test.dart
│   ├── merge_multiple_pdfs_test.dart
│   ├── scan_to_pdf_flow_test.dart
│   └── premium_gate_flow_test.dart
│
├── widget/                         # Widget behavior tests
│   ├── error_state_widget_test.dart
│   ├── file_tile_test.dart
│   ├── tool_card_test.dart
│   ├── search_bar_test.dart
│   ├── progress_overlay_test.dart
│   └── premium_badge_test.dart
│
├── helpers/                        # Shared test utilities
│   ├── mock_factories.dart          # All mock class definitions
│   ├── fake_database.dart           # In-memory Drift database
│   ├── test_data.dart               # Constants and fixtures
│   ├── result_matchers.dart         # Custom matchers for Result<T>
│   ├── provider_helpers.dart        # ProviderContainer setup
│   └── pump_app.dart               # Widget test helper
│
└── fixtures/                       # Test data files
    ├── sample_1page.pdf
    ├── sample_10page.pdf
    ├── password_protected.pdf
    ├── corrupted.pdf
    ├── large_100page.pdf
    ├── sample_image.jpg
    └── sample_signature.png
```

### 3.3 Test Helpers

```dart
// test/helpers/mock_factories.dart
import 'package:mocktail/mocktail.dart';

class MockPdfRepository extends Mock implements PdfRepository {}
class MockFileRepository extends Mock implements FileRepository {}
class MockAnnotationRepository extends Mock implements AnnotationRepository {}
class MockPdfEngine extends Mock implements IPdfEngine {}
class MockFileService extends Mock implements IFileService {}
class MockSecurityService extends Mock implements ISecurityService {}
class MockPremiumService extends Mock implements IPremiumService {}
class MockAdService extends Mock implements IAdService {}
class MockDatabase extends Mock implements AppDatabase {}

// test/helpers/result_matchers.dart
import 'package:flutter_test/flutter_test.dart';

Matcher isSuccess<T>() => isA<Success<T>>();
Matcher isFailure<T>() => isA<Failure<T>>();

Matcher isFailureWithCode(String code) => predicate<Result>(
  (r) => r is Failure && (r as Failure).error.code == code,
  'is failure with code "$code"',
);

Matcher isSuccessWithValue<T>(T value) => predicate<Result<T>>(
  (r) => r is Success<T> && (r as Success<T>).data == value,
  'is success with value $value',
);

// test/helpers/provider_helpers.dart
ProviderContainer createTestContainer({
  List<Override> overrides = const [],
}) {
  final container = ProviderContainer(overrides: overrides);
  addTearDown(container.dispose);
  return container;
}

// test/helpers/fake_database.dart
Future<AppDatabase> createTestDatabase() async {
  return AppDatabase.forTesting(NativeDatabase.memory());
}

// test/helpers/pump_app.dart
extension PumpApp on WidgetTester {
  Future<void> pumpApp(
    Widget widget, {
    List<Override> overrides = const [],
  }) async {
    await pumpWidget(
      ProviderScope(
        overrides: overrides,
        child: MaterialApp(home: widget),
      ),
    );
  }
}
```

---

## 4. UNIT TESTING

### 4.1 Priority Matrix (80 tests)

| **Priority** | **Module** | **Tests** | **What** |
|---|---|---|---|
| 🔴 P0 | `Result<T>` pattern | 8 | success, failure, when, mapSuccess, flatMap, valueOrNull |
| 🔴 P0 | AppFailure hierarchy | 6 | code, isRecoverable, getMessage for each category |
| 🔴 P0 | File repository | 10 | CRUD, exception→failure mapping, edge cases |
| 🔴 P0 | PDF repository | 8 | open, save, merge, split, compress |
| 🔴 P0 | Open PDF use case | 4 | success, file not found, corrupted, password required |
| 🔴 P0 | Save PDF use case | 4 | success, storage full, write error, atomic save |
| 🟡 P1 | Merge use case | 5 | success, validation (<2 files, >20 files), premium gate |
| 🟡 P1 | Split use case | 4 | success, invalid range, single page, corrupted |
| 🟡 P1 | Compress use case | 3 | success, already optimized, too large |
| 🟡 P1 | Security service | 6 | PBKDF2 hash, verify PIN, encrypt/decrypt roundtrip |
| 🟡 P1 | Premium check | 5 | active sub, expired, free tier limit, ad reward |
| 🟡 P1 | Bookmark use case | 4 | add, remove, list, duplicate prevention |
| 🟡 P1 | Annotation use case | 5 | add, update, delete, flatten |
| 🟢 P2 | File utils | 4 | size formatting, extension detection, path sanitization |
| 🟢 P2 | String extensions | 2 | truncate, capitalize |
| 🟢 P2 | Date formatting | 2 | relative ("5 min ago"), absolute |

### 4.2 Example: Result Pattern Tests

```dart
// test/core/errors/result_test.dart
group('Result<T>', () {
  test('success contains data and isSuccess is true', () {
    final result = Result.success(42);
    expect(result.isSuccess, isTrue);
    expect(result.isFailure, isFalse);
    expect(result.valueOrNull, 42);
    expect(result.failureOrNull, isNull);
  });

  test('failure contains error and isFailure is true', () {
    final result = Result<int>.failure(const FileNotFoundFailure());
    expect(result.isFailure, isTrue);
    expect(result.isSuccess, isFalse);
    expect(result.valueOrNull, isNull);
    expect(result.failureOrNull, isA<FileNotFoundFailure>());
  });

  test('when dispatches to correct callback', () {
    final success = Result.success('hello');
    final message = success.when(
      success: (data) => 'Got: $data',
      failure: (error) => 'Error: ${error.code}',
    );
    expect(message, 'Got: hello');
  });

  test('mapSuccess transforms success value', () {
    final result = Result.success(5);
    final mapped = result.mapSuccess((n) => n * 2);
    expect(mapped.valueOrNull, 10);
  });

  test('mapSuccess preserves failure', () {
    final result = Result<int>.failure(const StorageFullFailure());
    final mapped = result.mapSuccess((n) => n * 2);
    expect(mapped, isFailureWithCode('STORAGE_FULL'));
  });

  test('flatMap chains successful operations', () async {
    final result = Result.success(5);
    final chained = await result.flatMap(
      (n) async => Result.success('Number: $n'),
    );
    expect(chained.valueOrNull, 'Number: 5');
  });

  test('flatMap short-circuits on failure', () async {
    final result = Result<int>.failure(const FileNotFoundFailure());
    var called = false;
    final chained = await result.flatMap((n) async {
      called = true;
      return Result.success('$n');
    });
    expect(called, isFalse);
    expect(chained, isFailureWithCode('FILE_NOT_FOUND'));
  });
});
```

### 4.3 Example: Repository Exception Mapping

```dart
// test/features/pdf_viewer/data/pdf_repository_impl_test.dart
group('PdfRepositoryImpl.open', () {
  late PdfRepositoryImpl repo;
  late MockPdfEngine mockEngine;
  late MockFileService mockFileService;

  setUp(() {
    mockEngine = MockPdfEngine();
    mockFileService = MockFileService();
    repo = PdfRepositoryImpl(engine: mockEngine, fileService: mockFileService);
  });

  test('returns PdfDocument on success', () async {
    final testBytes = Uint8List.fromList([0x25, 0x50, 0x44, 0x46]); // %PDF
    when(() => mockFileService.readBytes(any())).thenAnswer((_) async => testBytes);
    when(() => mockEngine.parse(any())).thenReturn(MockPdfDocument());

    final result = await repo.open('/test/doc.pdf');
    expect(result, isSuccess<PdfDocument>());
  });

  test('returns FileNotFoundFailure when file does not exist', () async {
    when(() => mockFileService.readBytes(any()))
        .thenThrow(const FileSystemException('', '', OSError('', 2)));

    final result = await repo.open('/test/missing.pdf');
    expect(result, isFailureWithCode('FILE_NOT_FOUND'));
  });

  test('returns PdfCorruptedFailure on FormatException', () async {
    when(() => mockFileService.readBytes(any()))
        .thenAnswer((_) async => Uint8List.fromList([0, 1, 2]));
    when(() => mockEngine.parse(any())).thenThrow(const FormatException());

    final result = await repo.open('/test/corrupt.pdf');
    expect(result, isFailureWithCode('PDF_CORRUPTED'));
  });

  test('returns StorageFullFailure on ENOSPC', () async {
    when(() => mockFileService.readBytes(any()))
        .thenThrow(const FileSystemException('', '', OSError('', 28)));

    final result = await repo.open('/test/doc.pdf');
    expect(result, isFailureWithCode('STORAGE_FULL'));
  });

  test('returns UnknownFailure on unexpected exception', () async {
    when(() => mockFileService.readBytes(any()))
        .thenThrow(Exception('unexpected'));

    final result = await repo.open('/test/doc.pdf');
    expect(result, isFailureWithCode('UNKNOWN'));
  });
});
```

### 4.4 Example: Use Case with Premium Gate

```dart
// test/features/tools/merge/domain/merge_pdfs_usecase_test.dart
group('MergePdfsUseCase', () {
  late MergePdfsUseCase useCase;
  late MockPdfRepository mockRepo;
  late MockPremiumService mockPremium;

  setUp(() {
    mockRepo = MockPdfRepository();
    mockPremium = MockPremiumService();
    useCase = MergePdfsUseCase(pdfRepo: mockRepo, premiumService: mockPremium);
  });

  test('returns validation error for less than 2 files', () async {
    final result = await useCase.call(['/a.pdf']);
    expect(result, isFailureWithCode('VALIDATION_ERROR'));
  });

  test('returns validation error for more than 20 files', () async {
    final files = List.generate(21, (i) => '/file_$i.pdf');
    final result = await useCase.call(files);
    expect(result, isFailureWithCode('PDF_TOO_MANY_PAGES'));
  });

  test('returns FreeTierLimitFailure when not premium and limit reached', () async {
    when(() => mockPremium.canPerformOperation('merge'))
        .thenAnswer((_) async => false);

    final result = await useCase.call(['/a.pdf', '/b.pdf']);
    expect(result, isFailureWithCode('FREE_LIMIT'));
  });

  test('delegates to repository when all checks pass', () async {
    when(() => mockPremium.canPerformOperation('merge'))
        .thenAnswer((_) async => true);
    when(() => mockRepo.merge(any()))
        .thenAnswer((_) async => Result.success('/merged.pdf'));

    final result = await useCase.call(['/a.pdf', '/b.pdf']);
    expect(result, isSuccess<String>());
    verify(() => mockRepo.merge(['/a.pdf', '/b.pdf'])).called(1);
  });
});
```

---

## 5. WIDGET TESTING

### 5.1 Widget Test Priorities (25 tests)

| **Priority** | **Widget** | **Tests** | **What to Verify** |
|---|---|---|---|
| 🔴 P0 | `ErrorStateWidget` | 4 | Shows message, retry button visibility, icon per error type |
| 🔴 P0 | `FileTile` | 4 | Displays name/size/date, tap callback, long press selection, favorite toggle |
| 🟡 P1 | `ToolCard` | 3 | Displays icon/label, tap callback, premium badge visibility |
| 🟡 P1 | `SearchBar` | 3 | Text input, clear button, onChanged callback |
| 🟡 P1 | `ProgressOverlay` | 3 | Shows progress %, status text, cancel button |
| 🟡 P1 | `PremiumBadge` | 2 | Visible for premium features, hidden for free |
| 🟡 P1 | `EmptyState` | 2 | Shows illustration + message, CTA button callback |
| 🟢 P2 | `SnackBar` variants | 2 | Success/error styling, action button |
| 🟢 P2 | `FileCard` (grid) | 2 | Thumbnail, name truncation, favorite overlay |

### 5.2 Example: ErrorStateWidget Test

```dart
// test/widget/error_state_widget_test.dart
group('ErrorStateWidget', () {
  testWidgets('shows retry button for recoverable failures', (tester) async {
    var retried = false;
    await tester.pumpApp(
      ErrorStateWidget(
        failure: const PdfRenderFailure(),
        onRetry: () => retried = true,
      ),
    );

    expect(find.text('Could not display this page. Try scrolling'), findsOneWidget);
    expect(find.byType(ElevatedButton), findsOneWidget);

    await tester.tap(find.text('Retry'));
    expect(retried, isTrue);
  });

  testWidgets('hides retry button for non-recoverable failures', (tester) async {
    await tester.pumpApp(
      ErrorStateWidget(
        failure: const PdfCorruptedFailure(),
        onRetry: null,
      ),
    );

    expect(find.text('This PDF appears to be damaged'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
    expect(find.text('Go Back'), findsOneWidget);
  });

  testWidgets('shows premium CTA for FreeTierLimitFailure', (tester) async {
    await tester.pumpApp(
      ErrorStateWidget(
        failure: const FreeTierLimitFailure(),
        onRetry: null,
        secondaryAction: TextButton(
          onPressed: () {},
          child: const Text('Go Premium'),
        ),
      ),
    );

    expect(find.text('Go Premium'), findsOneWidget);
  });
});
```

---

## 6. INTEGRATION TESTING

### 6.1 Integration Test Priorities (15 tests)

| **Priority** | **Flow** | **Tests** | **Layers Tested** |
|---|---|---|---|
| 🔴 P0 | Open PDF → Read → Bookmark | 3 | Repo → UseCase → Provider → DB |
| 🔴 P0 | Edit → Annotate → Save | 3 | Editor → PDF Engine → File System |
| 🔴 P0 | Merge 3 PDFs | 2 | UseCase → Isolate → PDF Engine → FS |
| 🟡 P1 | Add/Remove PDF Password | 2 | UseCase → Syncfusion → File System |
| 🟡 P1 | Premium gate → Watch Ad → Unlock | 2 | Premium → Ad Service → UseCase |
| 🟡 P1 | Image → PDF conversion | 2 | Camera mock → Image Pipeline → PDF |
| 🟢 P2 | Full scan flow (camera → crop → PDF) | 1 | Camera → Image → PDF → DB |

### 6.2 Example: Open and Read PDF Integration

```dart
// test/integration/open_and_read_pdf_test.dart
group('Open and Read PDF (integration)', () {
  late AppDatabase testDb;
  late PdfRepositoryImpl pdfRepo;
  late FileRepositoryImpl fileRepo;
  late OpenPdfUseCase openUseCase;
  late AddBookmarkUseCase bookmarkUseCase;

  setUp(() async {
    testDb = await createTestDatabase();
    fileRepo = FileRepositoryImpl(database: testDb);
    pdfRepo = PdfRepositoryImpl(
      engine: SyncfusionPdfEngine(), // Real engine
      fileService: FileSystemService(),
    );
    openUseCase = OpenPdfUseCase(pdfRepo: pdfRepo, fileRepo: fileRepo);
    bookmarkUseCase = AddBookmarkUseCase(bookmarkRepo: BookmarkRepositoryImpl(database: testDb));
  });

  tearDown(() async {
    await testDb.close();
  });

  test('opens real PDF file and records in database', () async {
    const path = 'test/fixtures/sample_1page.pdf';
    final result = await openUseCase.call(path);

    expect(result, isSuccess<PdfDocument>());

    // Verify file was recorded in DB
    final recentFiles = await fileRepo.getRecentFiles(limit: 10);
    expect(recentFiles.valueOrNull?.length, 1);
  });

  test('returns PdfPasswordRequiredFailure for protected PDF', () async {
    const path = 'test/fixtures/password_protected.pdf';
    final result = await openUseCase.call(path);

    expect(result, isFailureWithCode('PDF_PASSWORD_REQUIRED'));
  });

  test('bookmark roundtrip: add, list, remove', () async {
    // Add bookmark
    final addResult = await bookmarkUseCase.call(
      fileId: 1, pageNumber: 5, label: 'Important',
    );
    expect(addResult, isSuccess());

    // List bookmarks
    final listResult = await bookmarkUseCase.listForFile(1);
    expect(listResult.valueOrNull?.length, 1);
    expect(listResult.valueOrNull?.first.pageNumber, 5);

    // Remove bookmark
    final removeResult = await bookmarkUseCase.remove(
      listResult.valueOrNull!.first.id,
    );
    expect(removeResult, isSuccess());
  });
});
```

---

## 7. SECURITY TESTING

### 7.1 Security Test Matrix (24 tests from SPD)

| **Category** | **Test** | **Priority** | **Method** |
|---|---|---|---|
| PIN hashing | PBKDF2 produces consistent hash for same input | 🔴 P0 | Unit |
| PIN hashing | Different salts produce different hashes | 🔴 P0 | Unit |
| PIN verification | Correct PIN accepted | 🔴 P0 | Unit |
| PIN verification | Incorrect PIN rejected | 🔴 P0 | Unit |
| Lockout | Counter increments on failure | 🔴 P0 | Unit (fake_async) |
| Lockout | 5 failures triggers 30s lockout | 🔴 P0 | Unit (fake_async) |
| File encryption | AES-GCM encrypt→decrypt roundtrip | 🔴 P0 | Unit |
| File encryption | Wrong password fails with auth error | 🔴 P0 | Unit |
| File encryption | Tampered ciphertext detected | 🔴 P0 | Unit |
| DB encryption | Database unreadable without key | 🔴 P0 | Integration |
| DB encryption | Database opens with correct key | 🔴 P0 | Integration |
| DB encryption | Wrong key fails gracefully | 🔴 P0 | Integration |
| PDF password | Add password → verify locked | 🟡 P1 | Integration |
| PDF password | Wrong password rejected | 🟡 P1 | Integration |
| Redaction | Text not extractable after redaction | 🟡 P1 | Integration |
| Secure delete | File contents overwritten | 🟡 P1 | Integration |
| Temp cleanup | Stale files removed | 🟡 P1 | Integration |
| Clipboard | Auto-clear after 60s | 🟡 P1 | Widget (fake_async) |
| `allowBackup` | Manifest flag set to false | 🟢 P2 | Manual |
| `FLAG_SECURE` | Screenshot returns black | 🟢 P2 | Manual |
| Root detection | Known paths checked | 🟢 P2 | Unit |
| Network config | Only local IPs allowed cleartext | 🟢 P2 | Manual |

### 7.2 Example: Encryption Roundtrip

```dart
group('FileEncryptionService', () {
  late FileEncryptionService service;

  setUp(() => service = FileEncryptionService());

  test('encrypt and decrypt roundtrip produces original data', () async {
    final original = utf8.encode('Sensitive PDF content 12345');
    final tempFile = File('${Directory.systemTemp.path}/test_encrypt.bin');
    await tempFile.writeAsBytes(original);

    // Encrypt
    final encResult = await service.encryptFile(tempFile.path, 'MyP@ssw0rd');
    expect(encResult, isSuccess<String>());

    // Decrypt
    final decResult = await service.decryptFile(encResult.valueOrNull!, 'MyP@ssw0rd');
    expect(decResult, isSuccess<Uint8List>());
    expect(decResult.valueOrNull, equals(original));

    // Cleanup
    await tempFile.delete();
    await File(encResult.valueOrNull!).delete();
  });

  test('wrong password returns PdfWrongPasswordFailure', () async {
    final tempFile = File('${Directory.systemTemp.path}/test_wrong_pw.bin');
    await tempFile.writeAsBytes(utf8.encode('data'));

    final encResult = await service.encryptFile(tempFile.path, 'correct');
    final decResult = await service.decryptFile(encResult.valueOrNull!, 'wrong');

    expect(decResult, isFailureWithCode('PDF_WRONG_PASSWORD'));
  });
});
```

---

## 8. PERFORMANCE TESTING

### 8.1 Performance Benchmarks

| **Operation** | **Benchmark** | **Max Acceptable** | **How to Measure** |
|---|---|---|---|
| App startup | `--trace-startup` | < 3s (medium tier) | CI: parse trace output |
| PDF open (10 pages) | Stopwatch in test | < 1s | Unit test with real PDF |
| PDF open (100 pages) | Stopwatch in test | < 3s | Unit test with real PDF |
| Merge 5 × 10-page PDFs | Stopwatch in test | < 10s | Integration test |
| Thumbnail generation | Stopwatch in test | < 2s per page | Unit test |
| DB query (recent files) | Stopwatch in test | < 50ms | Integration test |
| DB query (search) | Stopwatch in test | < 100ms | Integration test |

### 8.2 Memory Leak Detection

```dart
// Manual test script for memory leak detection
// Run: flutter run --profile
// Open DevTools → Memory tab → perform navigation loops

// Automated check pattern:
test('PdfDocument provider disposes on dewatch', () async {
  final container = createTestContainer(overrides: [
    pdfEngineProvider.overrideWithValue(MockPdfEngine()),
  ]);

  // Create subscription
  final sub = container.listen(pdfDocumentProvider('/test.pdf'), (_, __) {});
  await container.read(pdfDocumentProvider('/test.pdf').future);

  // Verify document is loaded
  expect(container.read(pdfDocumentProvider('/test.pdf')).valueOrNull, isNotNull);

  // Cancel subscription (simulates navigating away)
  sub.close();

  // Auto-dispose should trigger – verify via mock
  verify(() => mockDocument.dispose()).called(1);
});
```

---

## 9. ACCESSIBILITY TESTING

### 9.1 Automated Checks

| **Check** | **Tool** | **Integration** |
|---|---|---|
| Semantic labels present | `find.bySemanticsLabel()` | Widget tests |
| Touch targets ≥ 48dp | Manual measurement | Design review |
| Contrast ratios | Automated script using color values | CI lint rule |
| Focus order | `FocusNode` testing | Widget tests |

### 9.2 Example: Semantic Labels

```dart
testWidgets('FileTile has correct semantic labels', (tester) async {
  await tester.pumpApp(
    FileTile(
      file: FileEntity(name: 'report.pdf', sizeBytes: 2400000, lastOpened: DateTime.now()),
    ),
  );

  // Verify screen reader can describe the file
  expect(
    find.bySemanticsLabel(RegExp(r'report\.pdf.*2\.3 MB')),
    findsOneWidget,
  );
});
```

---

## 10. REGRESSION & SMOKE TESTING

### 10.1 Smoke Test Checklist (Pre-Release)

```markdown
## Manual Smoke Test (15 minutes)

### Core Flow
- [ ] Launch app → Home screen loads
- [ ] Tap recent file → PDF opens
- [ ] Scroll through PDF pages → smooth rendering
- [ ] Tap Edit → Editor opens with toolbar
- [ ] Add highlight annotation → visible on page
- [ ] Save → "Saved ✓" confirmation
- [ ] Back → returns to viewer with annotation persisted

### Tools
- [ ] Merge 2 PDFs → output created
- [ ] Split PDF → pages extracted
- [ ] Compress PDF → smaller file

### File Management
- [ ] Browse files → list/grid toggle works
- [ ] Delete file → moves to recycle bin
- [ ] Search → results appear

### Edge Cases
- [ ] Open corrupted PDF → error message shown
- [ ] Deny storage permission → graceful error
- [ ] Open very large PDF (100+ pages) → no crash
- [ ] Dark mode toggle → theme applies correctly
- [ ] Low storage → appropriate warning

### Device Targets
- [ ] Test on API 28 minimum device
- [ ] Test on low-end device (2-3GB RAM)
- [ ] Test fresh install (onboarding flows)
```

### 10.2 Regression Test Tags

```dart
// Use @Tags for selective test execution
@Tags(['regression'])
void main() {
  test('previously fixed: merge crash on empty file list', () {
    // Regression for bug #42
  });
}

// Run only regression suite: flutter test --tags regression
```

---

## 11. TEST DATA & FIXTURES

### 11.1 Required Test Fixtures

| **File** | **Description** | **Size** | **Used In** |
|---|---|---|---|
| `sample_1page.pdf` | Single page, text + image | ~100KB | Open, bookmark, annotate tests |
| `sample_10page.pdf` | Multi-page with TOC | ~500KB | Scroll, search, split tests |
| `password_protected.pdf` | AES-256 encrypted, password: "test123" | ~150KB | Password open/remove tests |
| `corrupted.pdf` | Intentionally malformed header | ~10KB | Error handling tests |
| `large_100page.pdf` | 100 pages, text-heavy | ~5MB | Performance, memory tests |
| `sample_image.jpg` | 1920×1080 photo | ~200KB | Image→PDF, scanner tests |
| `sample_signature.png` | Transparent PNG signature | ~50KB | Signature insertion tests |

### 11.2 Test Constants

```dart
// test/helpers/test_data.dart
class TestData {
  static const samplePdfPath = 'test/fixtures/sample_1page.pdf';
  static const multiPagePdfPath = 'test/fixtures/sample_10page.pdf';
  static const protectedPdfPath = 'test/fixtures/password_protected.pdf';
  static const protectedPdfPassword = 'test123';
  static const corruptedPdfPath = 'test/fixtures/corrupted.pdf';
  static const largePdfPath = 'test/fixtures/large_100page.pdf';
  static const sampleImagePath = 'test/fixtures/sample_image.jpg';

  static FileEntity sampleFile({
    String name = 'test.pdf',
    int sizeBytes = 1024000,
  }) => FileEntity(
    id: 1,
    path: '/test/$name',
    name: name,
    sizeBytes: sizeBytes,
    lastOpened: DateTime(2026, 3, 1),
    isFavorite: false,
  );
}
```

---

## 12. CI INTEGRATION & QUALITY GATES

### 12.1 CI Test Execution

```yaml
# From CICD_devops.md - test job
test:
  name: 🧪 Tests
  runs-on: ubuntu-latest
  steps:
    - uses: actions/checkout@v4
    - uses: subosito/flutter-action@v2
    - run: flutter pub get
    
    # Run all tests with coverage
    - run: flutter test --coverage --reporter=github
    
    # Run only fast unit tests (for PR feedback)
    - run: flutter test test/core/ test/features/ --reporter=github
      if: github.event_name == 'pull_request'
    
    # Run full suite including integration (for main branch)
    - run: flutter test --coverage --reporter=github
      if: github.ref == 'refs/heads/main'
    
    # Check coverage
    - name: Coverage gate
      run: |
        COVERAGE=$(lcov --summary coverage/lcov.info 2>/dev/null \
          | grep "lines" | awk '{print $2}' | tr -d '%')
        THRESHOLD=60
        if (( $(echo "$COVERAGE < $THRESHOLD" | bc -l) )); then
          echo "::error::Coverage ${COVERAGE}% below ${THRESHOLD}%"
          exit 1
        fi
```

### 12.2 Test Execution Speed Targets

| **Suite** | **Test Count** | **Max Duration** | **When Run** |
|---|---|---|---|
| Core unit tests | 20 | < 5 seconds | Every commit |
| All unit tests | 80 | < 15 seconds | Every PR |
| Widget tests | 25 | < 20 seconds | Every PR |
| Integration tests | 15 | < 60 seconds | Main branch only |
| Full suite | 125 | < 2 minutes | Main branch + release |

---

## 13. TESTING ROADMAP & PHASED PLAN

### 13.1 Sprint-by-Sprint Test Plan

| **Sprint** | **Features Built** | **Tests Written** | **Running Total** | **Coverage** |
|---|---|---|---|---|
| Sprint 1 | Result pattern, file system, DB | 25 (core + file repo) | 25 | 50% |
| Sprint 2 | PDF viewer, bookmarks | 15 (pdf repo + use cases) | 40 | 55% |
| Sprint 3 | PDF editor, annotations | 12 (editor providers + undo) | 52 | 58% |
| Sprint 4 | Merge, split, compress | 12 (tool use cases) | 64 | 60% |
| Sprint 5 | Image→PDF, scanner | 8 (convert + camera) | 72 | 62% |
| Sprint 6 | Security, passwords | 12 (security + crypto) | 84 | 64% |
| Sprint 7 | Premium, onboarding | 8 (IAP + premium gate) | 92 | 65% |
| Post-launch | Widget tests, regression | 33 (widgets + integration) | **125** | **80%** |

### 13.2 Test Maintenance Rules

| **Rule** | **When** |
|---|---|
| Fix broken tests **immediately** (same PR) | Test fails after code change |
| Add regression test with every bug fix | Bug reported → fix PR includes test |
| Review test quality monthly | First Monday of each month |
| Remove/update flaky tests within 24h | Flaky test detected in CI |
| Update fixtures when Syncfusion updates | Major dependency version bump |

---

## 14. TESTING WORKFLOW DIAGRAMS

### 14.1 Test Pyramid with Counts

```mermaid
graph TD
    subgraph Pyramid["🧪 Test Pyramid (125 total)"]
        E2E["🔝 Manual Smoke Tests<br/>5 scenarios<br/>Pre-release only"]
        INT["🔷 Integration Tests<br/>15 tests<br/>Cross-layer flows"]
        WIDGET["🟡 Widget Tests<br/>25 tests<br/>Component behavior"]
        UNIT["🟢 Unit Tests<br/>80 tests<br/>Logic + repositories"]
    end

    subgraph Speed["⚡ Execution Speed"]
        S1["Unit: < 15s"]
        S2["Widget: < 20s"]
        S3["Integration: < 60s"]
        S4["Full suite: < 2min"]
    end

    subgraph When["📅 When Run"]
        W1["Every commit → Core unit"]
        W2["Every PR → Unit + Widget"]
        W3["Main branch → Full suite"]
        W4["Pre-release → Manual smoke"]
    end

    style UNIT fill:#C8E6C9,stroke:#2E7D32
    style WIDGET fill:#FFF9C4,stroke:#F57F17
    style INT fill:#BBDEFB,stroke:#1565C0
    style E2E fill:#F3E5F5,stroke:#6A1B9A
```

### 14.2 Test-Driven Bug Fix Flow

```mermaid
graph TD
    BUG["🐛 Bug reported"] --> REPRODUCE["Reproduce locally"]
    REPRODUCE --> WRITE_TEST["Write failing test<br/>that exposes the bug"]
    WRITE_TEST --> VERIFY_FAIL["Verify test FAILS<br/>on current code"]
    VERIFY_FAIL --> FIX["Fix the bug"]
    FIX --> VERIFY_PASS["Verify test PASSES"]
    VERIFY_PASS --> TAG["Tag test with<br/>@Tags regression"]
    TAG --> PR["Create PR with<br/>fix + test"]
    PR --> CI["CI runs full suite"]
    CI --> MERGE["✅ Merge"]

    style BUG fill:#FFCDD2,stroke:#B71C1C
    style MERGE fill:#C8E6C9,stroke:#2E7D32
```

### 14.3 Layered Test Responsibility

```mermaid
graph TD
    subgraph UnitTests["🟢 Unit Tests (80)"]
        U1["Result pattern<br/>8 tests"]
        U2["AppFailure<br/>6 tests"]
        U3["File Repository<br/>10 tests"]
        U4["PDF Repository<br/>8 tests"]
        U5["Use Cases<br/>30 tests"]
        U6["Security Service<br/>6 tests"]
        U7["Premium Logic<br/>5 tests"]
        U8["Utils<br/>7 tests"]
    end

    subgraph WidgetTests["🟡 Widget Tests (25)"]
        W1["ErrorStateWidget<br/>4 tests"]
        W2["FileTile<br/>4 tests"]
        W3["ToolCard<br/>3 tests"]
        W4["SearchBar<br/>3 tests"]
        W5["Other Components<br/>11 tests"]
    end

    subgraph IntegrationTests["🔷 Integration (15)"]
        I1["Open → Read → Bookmark<br/>3 tests"]
        I2["Edit → Save<br/>3 tests"]
        I3["Merge PDFs<br/>2 tests"]
        I4["Password add/remove<br/>2 tests"]
        I5["Premium flow<br/>2 tests"]
        I6["Scan → PDF<br/>1 test"]
        I7["Image → PDF<br/>2 tests"]
    end

    UnitTests -->|"Catch logic bugs"| SAFE["🛡️ Safe to Ship"]
    WidgetTests -->|"Catch UI bugs"| SAFE
    IntegrationTests -->|"Catch wiring bugs"| SAFE

    style SAFE fill:#C8E6C9,stroke:#2E7D32
```

### 14.4 Coverage Growth Plan

```mermaid
gantt
    title Test Coverage Growth (Target: 80%)
    dateFormat YYYY-MM-DD
    axisFormat %b

    section MVP Development
    Sprint 1-3 Core (50%)        :s1, 2026-03-10, 50d
    Sprint 4-5 Tools (60%)       :s2, after s1, 35d
    Sprint 6-7 Polish (65%)      :s3, after s2, 35d

    section Post-Launch
    Month 1 Regression (70%)     :p1, after s3, 30d
    Month 2 Widgets (75%)        :p2, after p1, 30d
    Month 3 Steady (80%)         :p3, after p2, 30d

    section Milestones
    MVP Launch (65%)             :milestone, after s3, 0d
    Target Reached (80%)         :milestone, after p3, 0d
```
