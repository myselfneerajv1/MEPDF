# 🏗️ PDF PRO Editor – ULTRA DETAILED Development Roadmap
## Part 1: Philosophy, Architecture, Workflow & Phase 0-1 (Setup + Core)

**Version:** 8.0.0 (Micro-Detailing Edition) | **March 2026**  
**Split:** Part 1 of 3 | Part 2 = Phases 2-3 | Part 3 = Phases 4-5 + Release  
**Docs Referenced:** All 27 specification documents synthesized into actionable coding steps

---

## 📋 PART 1 CONTENTS
1. [Development Philosophy – Deep Dive](#1-development-philosophy)
2. [Spec-to-Code Mapping Matrix](#2-spec-to-code-mapping-matrix)
3. [Master Workflow Diagrams](#3-master-workflow-diagrams)
4. [Quality Gates Between Phases](#4-quality-gates-between-phases)
5. [Phase 0: Project Setup – File-Level Detail](#5-phase-0-project-setup)
6. [Phase 1: Core Infrastructure – File-Level Detail](#6-phase-1-core-infrastructure)
7. [Daily Developer Routine](#7-daily-developer-routine)
8. [Testing During Development](#8-testing-during-development)

---

## 1. DEVELOPMENT PHILOSOPHY

### 1.1 The Three Laws of Solo Development

| **Law** | **What It Means** | **Practical Rule** |
|---|---|---|
| **Law 1: Runnable > Perfect** | A working feature today beats a perfect one next week | Ship features that work, refactor later |
| **Law 2: Vertical > Horizontal** | Build DB→UseCase→UI for one feature, not all DBs at once | Each sprint delivers a testable feature |
| **Law 3: Measure > Guess** | Don't optimize what you haven't measured | Build first, profile second, optimize third |

### 1.2 How Each Document Maps to Each Phase

| **Document** | **Phase 0** | **Phase 1** | **Phase 2** | **Phase 3** | **Phase 4** | **Phase 5** |
|---|---|---|---|---|---|---|
| PRD | ✅ Features scope | — | ✅ Reader reqs | ✅ Tool reqs | ✅ Editor reqs | ✅ Polish |
| TAD | ✅ Folder setup | ✅ Architecture | ✅ PDF layer | ✅ Isolates | ✅ Canvas | — |
| UI/UX | — | ✅ Theme/tokens | ✅ Viewer UI | ✅ Tool UIs | ✅ Editor UI | ✅ Polish |
| Database Schema | — | ✅ All tables | ✅ File/Bookmark DAOs | ✅ Operations | ✅ Annotations | — |
| State Management | — | ✅ Core providers | ✅ Viewer providers | ✅ Tool providers | ✅ Editor providers | ✅ Premium |
| Error Handling | ✅ Result class | ✅ Failure types | ✅ PDF errors | ✅ Tool errors | ✅ Editor errors | — |
| Performance | — | ✅ Device tiers | ✅ Lazy loading | ✅ Isolates | ✅ Canvas perf | ✅ Benchmark |
| Security | — | ✅ SQLCipher | — | ✅ Encrypt tool | — | ✅ App lock |
| Testing | — | ✅ Test setup | ✅ Viewer tests | ✅ Tool tests | ✅ Editor tests | ✅ E2E |
| CI/CD | ✅ GitHub config | ✅ Lint rules | — | — | — | ✅ Release pipeline |
| Monetization | — | — | — | ✅ Daily limits | — | ✅ Ads + IAP |
| L10N | — | ✅ l10n setup | ✅ Reader strings | ✅ Tool strings | ✅ Editor strings | ✅ Hindi |
| Accessibility | — | ✅ Theme contrast | ✅ Viewer a11y | ✅ Tool a11y | ✅ Editor a11y | ✅ Audit |
| Analytics | — | ✅ Service setup | ✅ PDF events | ✅ Tool events | ✅ Editor events | ✅ Dashboard |
| Migration | — | ✅ v1 onCreate | — | ✅ v2 migration | — | ✅ v3 migration |
| Release/ASO | — | — | — | — | — | ✅ Full listing |

---

## 2. SPEC-TO-CODE MAPPING MATRIX

### For every feature, this is exactly which spec section you read and which file you create:

| **Feature** | **Read These Spec Sections** | **Create These Files** |
|---|---|---|
| Result<T> wrapper | error_handling §3.1 | `lib/core/error/result.dart` |
| AppFailure hierarchy | error_handling §3.2-3.6 | `lib/core/error/app_failure.dart` |
| Device tier detection | PERF_optimization §2 | `lib/core/utils/device_tier.dart` |
| Color scheme | UI/UX §2.1 | `lib/core/theme/app_colors.dart` |
| Typography scale | UI/UX §2.2 | `lib/core/theme/app_typography.dart` |
| Theme data | UI/UX §2.1-2.5 | `lib/core/theme/app_theme.dart` |
| Drift database | DATABASE_SCHEMA §2-3 | `lib/data/database/app_database.dart` |
| File entries table | DATABASE_SCHEMA §2.1 | `lib/data/database/tables/file_entries.dart` |
| FileDao | DATABASE_SCHEMA §7.1 | `lib/data/database/daos/file_dao.dart` |
| Hive settings | DATABASE_SCHEMA §4.1 | `lib/data/local/hive_service.dart` |
| File repository | TAD §data-layer | `lib/data/repositories/file_repository_impl.dart` |
| Open PDF use case | STATE_MANAGEMENT §6.1 | `lib/domain/usecases/open_pdf_use_case.dart` |
| PdfViewer provider | STATE_MANAGEMENT §4.3, §6.1 | `lib/presentation/providers/pdf_viewer_provider.dart` |
| Viewer screen | UI/UX §viewer-screens | `lib/presentation/screens/pdf_viewer_screen.dart` |
| Merge provider | STATE_MANAGEMENT §4.5, §6.2 | `lib/presentation/providers/merge_provider.dart` |
| Premium gate | MONETIZATION §9.2 | `lib/presentation/widgets/premium_gate.dart` |
| Ad service | MONETIZATION §4.2 | `lib/data/services/ad_service.dart` |
| Analytics service | ANALYTICS §4.1 | `lib/data/services/analytics_service.dart` |

---

## 3. MASTER WORKFLOW DIAGRAMS

### 3.1 Overall Development Flow

```mermaid
graph TD
    subgraph Phase0["⚡ Phase 0: Setup (Week 1)"]
        P0A["Create Flutter project"] --> P0B["Folder structure"]
        P0B --> P0C["Add dependencies"]
        P0C --> P0D["Result + AppFailure"]
        P0D --> P0E["Run on device ✅"]
    end

    subgraph Phase1["🏗️ Phase 1: Core (Weeks 2-3)"]
        P1A["Drift DB + Tables"] --> P1B["DAOs + Queries"]
        P1B --> P1C["Theme System"]
        P1C --> P1D["Navigation Shell"]
        P1D --> P1E["Home + Browser screens"]
        P1E --> P1F["Files shown on device ✅"]
    end

    subgraph Phase2["📖 Phase 2: Reader (Weeks 4-6)"]
        P2A["PDF Engine integrate"] --> P2B["Viewer screen"]
        P2B --> P2C["Bookmarks feature"]
        P2C --> P2D["Search feature"]
        P2D --> P2E["Reading modes"]
        P2E --> P2F["USABLE APP ✅"]
    end

    subgraph Phase3["🔧 Phase 3: Tools (Weeks 7-9)"]
        P3A["Merge + Split"] --> P3B["Compress + Convert"]
        P3B --> P3C["Scanner"]
        P3C --> P3D["Encrypt + Watermark"]
        P3D --> P3E["All tools work ✅"]
    end

    subgraph Phase4["✏️ Phase 4: Editor (Weeks 10-12)"]
        P4A["Highlight + Draw"] --> P4B["Text + Shapes"]
        P4B --> P4C["Signatures"]
        P4C --> P4D["Undo/Redo"]
        P4D --> P4E["Full editor ✅"]
    end

    subgraph Phase5["🚀 Phase 5: Release (Weeks 13-14)"]
        P5A["AdMob + IAP"] --> P5B["Premium gate"]
        P5B --> P5C["L10N + A11Y"]
        P5C --> P5D["Play Store listing"]
        P5D --> P5E["LAUNCH 🚀"]
    end

    Phase0 --> Phase1 --> Phase2 --> Phase3 --> Phase4 --> Phase5

    style P2F fill:#C8E6C9,stroke:#2E7D32
    style P5E fill:#FFD700,stroke:#B8860B
```

### 3.2 Single Feature Implementation Workflow

```mermaid
graph TD
    START["Pick feature<br/>from sprint backlog"] --> READ["Read spec sections<br/>(5-10 min)"]
    READ --> DB{"Needs<br/>DB table?"}
    
    DB -->|Yes| TABLE["Create Drift table<br/>+ DAO queries"]
    DB -->|No| ENTITY["Create domain entity"]
    TABLE --> ENTITY
    
    ENTITY --> REPO_I["Create repository<br/>interface (domain/)"]
    REPO_I --> REPO_IMPL["Create repository<br/>implementation (data/)"]
    REPO_IMPL --> UC["Create use case<br/>(single call() method)"]
    UC --> PROVIDER["Create Riverpod<br/>provider"]
    PROVIDER --> BUILD_RUN["dart run build_runner<br/>build"]
    
    BUILD_RUN --> UI["Build UI screen<br/>+ widgets"]
    UI --> DEVICE["Run on real device"]
    DEVICE --> WORKS{"Feature<br/>works?"}
    
    WORKS -->|Yes| TEST["Write 1-2<br/>unit tests"]
    WORKS -->|No| DEBUG["Debug + fix"]
    DEBUG --> DEVICE
    
    TEST --> ANALYTICS["Add analytics<br/>event logging"]
    ANALYTICS --> A11Y["Add semantic<br/>labels"]
    A11Y --> COMMIT["git commit -m<br/>'feat: feature-name'"]
    COMMIT --> DONE["✅ Feature done<br/>Update task.md"]

    style DONE fill:#C8E6C9,stroke:#2E7D32
    style DEVICE fill:#FFF9C4,stroke:#F57F17
```

### 3.3 Code Generation Workflow (Run After Every Provider/Entity Change)

```mermaid
graph LR
    CHANGE["Edit @riverpod /<br/>@freezed / @DriftDatabase"] --> CMD["dart run build_runner<br/>build --delete-conflicting-outputs"]
    CMD --> GEN["Generated files:<br/>*.g.dart<br/>*.freezed.dart"]
    GEN --> COMPILE["flutter run /<br/>hot restart"]

    style CMD fill:#FFF9C4,stroke:#F57F17
```

---

## 4. QUALITY GATES BETWEEN PHASES

### 4.1 Gate Criteria (Must Pass Before Moving to Next Phase)

| **Gate** | **Criteria** | **How to Verify** |
|---|---|---|
| **G0 → G1** | Project builds, runs on device, folder structure correct | `flutter run` succeeds |
| **G1 → G2** | DB opens, theme toggles, navigation works, files listed | Open app → see file list |
| **G2 → G3** | Open any PDF, navigate pages, bookmark, search works, 0 crashes | Test with 5 different PDFs |
| **G3 → G4** | All 8 tools work, daily limits enforced, progress shown | Run each tool 3 times |
| **G4 → G5** | All annotations save/load, undo/redo works, auto-save works | Create 10 annotations, undo 5, reload |
| **G5 → Launch** | Ads show, IAP works, TalkBack navigable, Hindi works | Full manual QA checklist |

### 4.2 Quality Gate Checklist Template

```markdown
## Gate G2 → G3 Checklist (Before Starting Tools)
- [ ] Open 5MB PDF → renders in < 2s
- [ ] Open 50+ page PDF → smooth scrolling
- [ ] Open encrypted PDF → password prompt works
- [ ] Bookmark 3 pages → persist after app restart
- [ ] Search "the" → highlights all matches
- [ ] Night mode → dark background, white text
- [ ] Sepia mode → warm tint applies
- [ ] Rotate device → layout adapts
- [ ] Kill app → reopen → last file shows in recents
- [ ] 0 crashes in 10 minutes of usage
```

---

## 5. PHASE 0: PROJECT SETUP – FILE-LEVEL DETAIL

### Day 1: Create Project + Folder Structure

```bash
# Step 1: Create Flutter project
flutter create --org com.pdfpro --project-name pdf_pro_editor --platforms android .

# Step 2: Verify it runs
flutter run
```

### Day 1 (continued): Create EVERY folder

```
lib/
├── app.dart                          ← MaterialApp + ProviderScope
├── main.dart                         ← Entry point + initialization
│
├── core/
│   ├── constants/
│   │   ├── app_constants.dart        ← Timeouts, limits, magic numbers
│   │   └── route_paths.dart          ← '/home', '/viewer/:path', etc.
│   ├── error/
│   │   ├── app_failure.dart          ← Base class + all failure types
│   │   └── result.dart               ← Result<T> = Success | Failure
│   ├── extensions/
│   │   ├── context_extensions.dart   ← context.colorScheme, context.l10n
│   │   ├── date_extensions.dart      ← DateTime.timeAgo, .formatShort
│   │   └── file_extensions.dart      ← File.sizeFormatted, .extension
│   ├── theme/
│   │   ├── app_colors.dart           ← Light + Dark + AMOLED palettes
│   │   ├── app_theme.dart            ← ThemeData builder
│   │   └── app_typography.dart       ← TextStyles, Google Fonts
│   └── utils/
│       ├── app_logger.dart           ← Debug/release logging
│       ├── device_tier.dart          ← Budget/mid/high detection
│       └── platform_utils.dart       ← Android version checks
│
├── data/
│   ├── database/
│   │   ├── app_database.dart         ← @DriftDatabase + migration
│   │   ├── app_database.g.dart       ← Generated
│   │   ├── tables/
│   │   │   ├── file_entries.dart
│   │   │   ├── bookmarks.dart
│   │   │   ├── annotations.dart
│   │   │   ├── signatures.dart
│   │   │   ├── recycle_bin_entries.dart
│   │   │   ├── recent_searches.dart
│   │   │   ├── operation_history.dart
│   │   │   ├── premium_state.dart
│   │   │   └── analytics_entries.dart
│   │   └── daos/
│   │       ├── file_dao.dart
│   │       ├── bookmark_dao.dart
│   │       ├── annotation_dao.dart
│   │       ├── operation_history_dao.dart
│   │       └── analytics_dao.dart
│   ├── local/
│   │   ├── hive_service.dart         ← Hive init + settings box
│   │   └── secure_storage_service.dart
│   ├── repositories/
│   │   ├── file_repository_impl.dart
│   │   ├── pdf_repository_impl.dart
│   │   ├── bookmark_repository_impl.dart
│   │   └── annotation_repository_impl.dart
│   └── services/
│       ├── ad_service.dart
│       ├── analytics_service.dart
│       ├── billing_service.dart
│       ├── file_scanner_service.dart
│       └── permission_service.dart
│
├── domain/
│   ├── entities/
│   │   ├── file_entry.dart           ← @freezed
│   │   ├── bookmark.dart
│   │   ├── annotation_entity.dart
│   │   ├── signature_entity.dart
│   │   └── premium_status.dart
│   ├── repositories/
│   │   ├── file_repository.dart      ← Abstract interface
│   │   ├── pdf_repository.dart
│   │   ├── bookmark_repository.dart
│   │   └── annotation_repository.dart
│   └── usecases/
│       ├── files/
│       │   ├── scan_files_use_case.dart
│       │   ├── get_recent_files_use_case.dart
│       │   └── delete_file_use_case.dart
│       ├── pdf/
│       │   ├── open_pdf_use_case.dart
│       │   └── save_pdf_use_case.dart
│       ├── bookmarks/
│       │   ├── add_bookmark_use_case.dart
│       │   └── remove_bookmark_use_case.dart
│       └── tools/
│           ├── merge_pdfs_use_case.dart
│           ├── split_pdf_use_case.dart
│           ├── compress_pdf_use_case.dart
│           └── image_to_pdf_use_case.dart
│
├── presentation/
│   ├── providers/
│   │   ├── core/
│   │   │   ├── theme_provider.dart
│   │   │   ├── locale_provider.dart
│   │   │   └── permission_provider.dart
│   │   ├── files/
│   │   │   ├── file_browser_provider.dart
│   │   │   ├── recent_files_provider.dart
│   │   │   └── file_sort_provider.dart
│   │   ├── viewer/
│   │   │   ├── pdf_viewer_provider.dart
│   │   │   ├── bookmarks_provider.dart
│   │   │   └── pdf_search_provider.dart
│   │   ├── editor/
│   │   │   ├── editor_provider.dart
│   │   │   ├── tool_config_provider.dart
│   │   │   └── undo_redo_provider.dart
│   │   └── tools/
│   │       ├── merge_provider.dart
│   │       ├── split_provider.dart
│   │       ├── compress_provider.dart
│   │       └── premium_state_provider.dart
│   ├── screens/
│   │   ├── home/
│   │   │   └── home_screen.dart
│   │   ├── browser/
│   │   │   └── file_browser_screen.dart
│   │   ├── viewer/
│   │   │   └── pdf_viewer_screen.dart
│   │   ├── editor/
│   │   │   └── pdf_editor_screen.dart
│   │   ├── tools/
│   │   │   ├── merge_screen.dart
│   │   │   ├── split_screen.dart
│   │   │   ├── compress_screen.dart
│   │   │   └── scanner_screen.dart
│   │   ├── settings/
│   │   │   └── settings_screen.dart
│   │   └── premium/
│   │       └── paywall_screen.dart
│   ├── widgets/
│   │   ├── common/
│   │   │   ├── app_button.dart
│   │   │   ├── app_card.dart
│   │   │   ├── error_state_widget.dart
│   │   │   ├── loading_shimmer.dart
│   │   │   └── empty_state_widget.dart
│   │   ├── files/
│   │   │   ├── file_tile.dart
│   │   │   └── tool_card.dart
│   │   ├── viewer/
│   │   │   ├── page_indicator.dart
│   │   │   └── thumbnail_panel.dart
│   │   └── editor/
│   │       ├── editor_toolbar.dart
│   │       ├── color_picker.dart
│   │       └── signature_pad.dart
│   └── navigation/
│       ├── app_router.dart           ← GoRouter config
│       └── shell_scaffold.dart       ← Bottom nav wrapper
│
└── l10n/
    ├── app_en.arb                    ← English strings
    └── app_hi.arb                    ← Hindi strings

test/
├── core/
│   └── error/
│       └── result_test.dart
├── data/
│   └── daos/
│       └── file_dao_test.dart
├── domain/
│   └── usecases/
│       ├── merge_pdfs_use_case_test.dart
│       └── compress_pdf_use_case_test.dart
└── presentation/
    └── providers/
        └── file_browser_provider_test.dart
```

### Day 2: Core Utilities (Create These Files First)

**File 1: `lib/core/error/result.dart`** – Read: error_handling.md §3.1
```dart
// Sealed class: every operation returns Result<T>
sealed class Result<T> {
  const Result();
  const factory Result.success(T data) = Success<T>;
  const factory Result.failure(AppFailure failure) = Failure<T>;

  R when<R>({
    required R Function(T data) success,
    required R Function(AppFailure failure) failure,
  });
}
```

**File 2: `lib/core/error/app_failure.dart`** – Read: error_handling.md §3.2-3.6
```dart
// Base class + 12 concrete failure types
// FileNotFoundFailure, StorageFullFailure, PdfCorruptedFailure, etc.
```

**File 3: `lib/core/utils/device_tier.dart`** – Read: PERF_optimization.md §2
```dart
// Detect budget/mid/high tier from RAM + CPU info
```

**File 4: `lib/core/utils/app_logger.dart`** – Read: error_handling.md §8
```dart
// Debug-only logger, filtered in release
```

### Day 3-4: Theme System

**File 5: `lib/core/theme/app_colors.dart`** – Read: UI/UX §2.1
```dart
// Light, Dark, AMOLED color schemes using ColorScheme.fromSeed()
```

**File 6: `lib/core/theme/app_typography.dart`** – Read: UI/UX §2.2
```dart
// Google Fonts Inter, complete TextTheme
```

**File 7: `lib/core/theme/app_theme.dart`** – Read: UI/UX §2.1-2.5
```dart
// ThemeData.light() and ThemeData.dark() with all customizations
```

### Day 5-7: Wire Up & Run

**File 8: `lib/main.dart`** – Read: STATE_MANAGEMENT.md §2.3
```dart
// WidgetsFlutterBinding, initialize services, ProviderScope, runApp
```

**File 9: `lib/app.dart`** – Read: TAD §app-root
```dart
// MaterialApp.router with GoRouter, theme, locale
```

> **Gate G0 Check:** `flutter run` → app shows on device with custom theme ✅

---

## 6. PHASE 1: CORE INFRASTRUCTURE – FILE-LEVEL DETAIL

### Sprint 1 (Week 2): Database + Settings

**Day 1-2: Database Tables** – Read: DATABASE_SCHEMA.md §2-3

Create each table file. Example ordering:

| **Order** | **File** | **Depends On** | **Spec Section** |
|---|---|---|---|
| 1 | `tables/file_entries.dart` | Nothing | SCHEMA §2.1 |
| 2 | `tables/bookmarks.dart` | file_entries (FK) | SCHEMA §2.2 |
| 3 | `tables/annotations.dart` | file_entries (FK) | SCHEMA §2.3 |
| 4 | `tables/signatures.dart` | Nothing | SCHEMA §2.4 |
| 5 | `tables/recycle_bin_entries.dart` | Nothing | SCHEMA §2.5 |
| 6 | `tables/operation_history.dart` | Nothing | SCHEMA §2.7 |
| 7 | `tables/premium_state.dart` | Nothing | SCHEMA §2.8 |
| 8 | `tables/recent_searches.dart` | Nothing | SCHEMA §2.6 |
| 9 | `tables/analytics_entries.dart` | Nothing | ANALYTICS §4.2 |
| 10 | `app_database.dart` | All tables | SCHEMA §1 |

After creating: `dart run build_runner build --delete-conflicting-outputs`

**Day 3: DAOs** – Read: DATABASE_SCHEMA.md §7

| **Order** | **DAO** | **Key Queries** |
|---|---|---|
| 1 | `file_dao.dart` | getAllFiles, getRecent, insertFile, updateLastOpened, search |
| 2 | `bookmark_dao.dart` | getForFile, isPageBookmarked, insert, delete |
| 3 | `annotation_dao.dart` | getForPage, insert, update, delete |
| 4 | `operation_history_dao.dart` | getTodayCount, logOperation |
| 5 | `analytics_dao.dart` | insert, getByPrefix, countEvents, deleteOlderThan |

**Day 4: Hive + Settings** – Read: DATABASE_SCHEMA.md §4

```dart
// hive_service.dart: init Hive, open settings box, typed getters/setters
// Keys from DATABASE_SCHEMA.md §4.1: theme_mode, reading_mode, font_size, etc.
```

**Day 5: Analytics + Logger Setup** – Read: ANALYTICS_EVENTS.md §4

```dart
// analytics_service.dart: log(), logSampled(), convenience extensions
// Wire into providers for use in Phase 2+
```

### Sprint 2 (Week 3): Navigation + File Scanner + Home Screen

**Day 1-2: Navigation** – Read: TAD §routing

| **File** | **Content** | **Spec** |
|---|---|---|
| `app_router.dart` | GoRouter: routes for home, browser, viewer, editor, tools, settings | TAD §routing |
| `shell_scaffold.dart` | Bottom nav: Home, Browser, Tools, Settings tabs | UI/UX §home |

**Day 3: File Scanner** – Read: TAD §data-layer

```dart
// file_scanner_service.dart:
//   1. Request storage permission
//   2. Scan /storage/emulated/0/ for *.pdf files
//   3. Return List<FileEntry> with name, path, size, date
//   4. Save to database via FileDao
// IMPORTANT: Use Isolate for scanning (don't block UI)
```

**Day 4-5: Home + File Browser Screens** – Read: UI/UX §home-screen, §file-browser

| **File** | **Widgets** | **Provider** |
|---|---|---|
| `home_screen.dart` | Tool grid (6 cards) + recent files list | `recentFilesProvider` |
| `tool_card.dart` | Icon + title + daily limit badge | — |
| `file_browser_screen.dart` | List/grid toggle + sort dropdown + search | `fileBrowserProvider` |
| `file_tile.dart` | Thumbnail + name + size + date | — |
| `empty_state_widget.dart` | Illustration + "No PDFs found" | — |
| `loading_shimmer.dart` | Skeleton loading placeholder | — |

**Day 6-7: Settings + File Operations**

| **File** | **Features** |
|---|---|
| `settings_screen.dart` | Theme picker, language (placeholder), app lock (placeholder), about |
| `theme_provider.dart` | Toggle light/dark/AMOLED, persist to Hive |
| File long-press actions | Favorite, share, delete (move to recycle bin), info dialog |

> **Gate G1 Check:** App opens → shows recent PDFs → file browser lists all device PDFs → theme toggles → settings work ✅

---

## 7. DAILY DEVELOPER ROUTINE

### 7.1 The 6-Step Daily Process

```mermaid
graph LR
    PLAN["📋 Plan<br/>(10 min)<br/>Read spec +<br/>pick feature"] --> CODE["💻 Code<br/>(3-4 hours)<br/>DB → UC →<br/>Provider → UI"]
    CODE --> GENERATE["⚙️ Generate<br/>(2 min)<br/>build_runner"]
    GENERATE --> TEST_DEVICE["📱 Test<br/>(30 min)<br/>Run on device"]
    TEST_DEVICE --> FIX["🔧 Fix<br/>(1 hour)<br/>Debug issues"]
    FIX --> COMMIT["✅ Commit<br/>(5 min)<br/>git commit + push"]
```

### 7.2 When to Run Build Runner

| **After Editing** | **Command** | **Generated Files** |
|---|---|---|
| Any `@riverpod` provider | `dart run build_runner build` | `*.g.dart` |
| Any `@freezed` class | Same | `*.freezed.dart` |
| Any Drift table/DAO | Same | `app_database.g.dart` |
| **Tip:** Use watch mode during dev | `dart run build_runner watch` | Auto-regenerates |

---

## 8. TESTING DURING DEVELOPMENT

### 8.1 When to Write Tests

```
Phase 0-1: Write tests for Result<T> and critical DAOs only
Phase 2-3: Write use case tests after each feature works on device
Phase 4:   Write widget tests for editor (complex interactions)
Phase 5:   Write integration tests + accessibility tests
```

### 8.2 Test Pyramid Per Phase

| **Phase** | **Unit** | **Widget** | **Integration** |
|---|---|---|---|
| Phase 1 | 10 (DAO queries) | 0 | 0 |
| Phase 2 | 15 (use cases) | 5 (viewer widgets) | 0 |
| Phase 3 | 20 (tool use cases) | 5 (tool screens) | 1 (merge flow) |
| Phase 4 | 10 (editor logic) | 10 (annotation widgets) | 1 (edit flow) |
| Phase 5 | 5 (billing) | 5 (a11y) | 2 (E2E) |
| **Total** | **60** | **25** | **4** |

### 8.3 Test-After-Feature Pattern

```dart
// 1. Build the feature (no tests yet)
// 2. Test manually on device (verify it works)
// 3. THEN write 1-2 unit tests to lock the behavior

// Example: After merge tool works on device…
test('MergePdfsUseCase merges 3 files', () async {
  when(() => mockRepo.merge(any())).thenAnswer((_) async =>
    Result.success('/output.pdf'));

  final result = await useCase.call(files: ['/a.pdf', '/b.pdf', '/c.pdf']);

  expect(result, isA<Success>());
  verify(() => mockRepo.merge(any())).called(1);
});
```

---

> **📦 Continue to Part 2** for Phases 2-3 (PDF Reader + All Tools) with file-level detail
> **📦 Continue to Part 3** for Phases 4-5 (Editor + Release) with launch checklist
