# 🏗️ PDF PRO Editor – ULTRA DETAILED Development Roadmap
## Part 2: Phase 2 (PDF Reader) + Phase 3 (Tools) – Micro Detail

**Version:** 8.0.0 | **March 2026**  
**Part 2 of 3** | Covers Weeks 4–9, Sprints 3–8

---

## 📋 PART 2 CONTENTS
1. [Phase 2 Overview: PDF Reader](#1-phase-2-overview)
2. [Sprint 3: Basic PDF Viewer – Day-by-Day](#2-sprint-3-basic-pdf-viewer)
3. [Sprint 4: Viewer Enhancements – Day-by-Day](#3-sprint-4-viewer-enhancements)
4. [Sprint 5: Bookmarks + Search – Day-by-Day](#4-sprint-5-bookmarks--search)
5. [Phase 2 Quality Gate](#5-phase-2-quality-gate)
6. [Phase 3 Overview: PDF Tools](#6-phase-3-overview)
7. [Sprint 6: Merge + Split – Day-by-Day](#7-sprint-6-merge--split)
8. [Sprint 7: Compress + Convert – Day-by-Day](#8-sprint-7-compress--convert)
9. [Sprint 8: Scanner + Encrypt – Day-by-Day](#9-sprint-8-scanner--encrypt)
10. [Phase 3 Quality Gate](#10-phase-3-quality-gate)
11. [Tool Implementation Pattern (Reusable Template)](#11-tool-implementation-pattern)
12. [Phase 2-3 Workflow Diagrams](#12-phase-2-3-workflow-diagrams)

---

## 1. PHASE 2 OVERVIEW

### Goal: First Usable App – PDF Reader That People Would Actually Use

```
Week 4: Can open and read any PDF on the device
Week 5: Night mode, zoom, thumbnails, smooth experience
Week 6: Bookmarks + text search → PUBLISH AS BETA
```

### Files Created in Phase 2 (24 files)

| **Layer** | **Files** | **Count** |
|---|---|---|
| Domain entities | `pdf_document.dart`, `bookmark.dart`, `search_result.dart` | 3 |
| Domain use cases | `open_pdf_uc.dart`, `add_bookmark_uc.dart`, `remove_bookmark_uc.dart`, `search_pdf_uc.dart` | 4 |
| Domain repos (interface) | `pdf_repository.dart`, `bookmark_repository.dart` | 2 |
| Data repos (impl) | `pdf_repository_impl.dart`, `bookmark_repository_impl.dart` | 2 |
| Providers | `pdf_viewer_provider.dart`, `current_page_provider.dart`, `bookmarks_provider.dart`, `pdf_search_provider.dart`, `reading_mode_provider.dart`, `viewer_panel_provider.dart` | 6 |
| Screens | `pdf_viewer_screen.dart` | 1 |
| Widgets | `page_indicator.dart`, `thumbnail_panel.dart`, `bookmarks_panel.dart`, `search_panel.dart`, `reading_mode_button.dart`, `viewer_toolbar.dart` | 6 |

---

## 2. SPRINT 3: BASIC PDF VIEWER – DAY-BY-DAY

### Day 1: Domain Layer

**Step 1:** Create `lib/domain/entities/pdf_document.dart`
```dart
// @freezed class with: path, name, pageCount, isEncrypted, sizeBytes
// Read: STATE_MANAGEMENT.md §5.2 for PdfViewerState
```

**Step 2:** Create `lib/domain/repositories/pdf_repository.dart`
```dart
// Abstract interface:
//   Future<Result<PdfDocument>> open(String path)
//   Future<Result<void>> close(String path)
// Read: TAD §domain-layer
```

**Step 3:** Create `lib/domain/usecases/pdf/open_pdf_use_case.dart`
```dart
// Single call() method:
//   1. Validate file exists
//   2. Call pdfRepository.open(path)
//   3. Log to fileDao.updateLastOpened(path)
//   4. Log analytics: pdf_open_success
//   5. Return Result<PdfDocument>
// Read: STATE_MANAGEMENT.md §6.1
```

### Day 2: Data Layer

**Step 4:** Create `lib/data/repositories/pdf_repository_impl.dart`
```dart
// Uses Syncfusion to load PDF:
//   PdfDocument.openData(File(path).readAsBytesSync())
// Catches: FileSystemException → FileNotFoundFailure
// Catches: PdfException → PdfCorruptedFailure
// Catches: PdfPasswordException → show password dialog
// Read: error_handling.md §4 (data layer errors)
```

### Day 3: Provider Layer

**Step 5:** Create `lib/presentation/providers/viewer/pdf_viewer_provider.dart`
```dart
// @riverpod class PdfViewer extends _$PdfViewer
// build(String path): open PDF via use case, return AsyncValue<PdfViewerState>
// Methods: goToPage(), setZoom(), setReadingMode(), togglePanel()
// Auto-dispose: close document in ref.onDispose()
// Read: STATE_MANAGEMENT.md §4.3, §6.1
```

**Step 6:** Run `dart run build_runner build`

### Day 4-5: UI Layer

**Step 7:** Create `lib/presentation/screens/viewer/pdf_viewer_screen.dart`
```dart
// ConsumerWidget that:
//   1. ref.watch(pdfViewerProvider(path))
//   2. .when(loading: skeleton, error: retry, data: viewerBody)
//   3. AppBar: back, title (filename), share, bookmark toggle
//   4. Body: SfPdfViewer widget from Syncfusion
//   5. Bottom: page indicator "Page 3 of 20"
// Read: UI/UX §viewer-screens
```

**Step 8:** Create `lib/presentation/widgets/viewer/page_indicator.dart`
```dart
// Animated pill showing "3 / 20" with tap to open go-to-page dialog
// Semantics label: "Page 3 of 20" (ACCESSIBILITY.md §10.2)
```

**Step 9:** Wire navigation: Home → tap file → push `/viewer/:path`

### Day 6-7: Test on Device + Fix Issues

```
Manual test checklist:
□ Open small PDF (5 pages) → renders instantly
□ Open large PDF (100+ pages) → no crash, loads within 3s
□ Open PDF from Downloads folder
□ Open PDF from WhatsApp/Telegram saved folder
□ Swipe between pages → smooth 60fps
□ Rotate device → page adapts
□ System back button → returns to home
□ File shows in "Recent Files" after opening
□ Analytics event logged: pdf_open_success
```

**Write test:** `test/domain/usecases/open_pdf_use_case_test.dart`

---

## 3. SPRINT 4: VIEWER ENHANCEMENTS – DAY-BY-DAY

### Day 1-2: Reading Modes

| **File** | **What** | **Spec** |
|---|---|---|
| `reading_mode_provider.dart` | NotifierProvider: day/night/sepia | STATE_MGMT §4.3 |
| `reading_mode_button.dart` | 3-state toggle in app bar | UI/UX §viewer |
| Update `pdf_viewer_screen.dart` | Apply `ColorFiltered` widget over PDF viewer | PERF §render |

**Night mode:** `ColorFilter.matrix()` with inverted luminance  
**Sepia mode:** `ColorFilter.matrix()` with warm tint overlay

### Day 3: Zoom Controls

```dart
// Add zoom buttons (+/-) floating over viewer
// Wire to pdfViewerProvider.setZoom(level)
// Pinch-to-zoom: already built into SfPdfViewer
// Add accessibility: zoom buttons ≥48dp, semantic labels
// Read: ACCESSIBILITY.md §5.3 (gesture alternatives)
```

### Day 4-5: Thumbnail Panel

| **File** | **What** |
|---|---|
| `viewer_panel_provider.dart` | NotifierProvider for panel state (none/thumbnails/bookmarks/search) |
| `thumbnail_panel.dart` | Side panel with page thumbnail grid, tap to navigate |
| Update viewer screen | Slide-in panel from right, `AnimatedContainer` |

**Performance note:** Generate thumbnails lazily, only visible pages. Use `SfPdfViewer.extractPage()` for thumbnail images. Cache in temp directory.

### Day 6-7: Polish + Test

```
Test checklist:
□ Night mode → verify dark background, readable text
□ Sepia mode → warm tint, comfortable for reading
□ Zoom in 5× → text sharp, can scroll around
□ Zoom buttons → accessible without pinch gesture
□ Thumbnails panel → opens smoothly, shows all pages
□ Tap thumbnail → navigates to that page
□ Rotate in night mode → keeps night mode
□ Memory: open 100-page PDF, check RAM < 200MB
```

---

## 4. SPRINT 5: BOOKMARKS + SEARCH – DAY-BY-DAY

### Day 1-2: Bookmarks Feature (Full Stack)

| **Order** | **File** | **Action** | **Spec** |
|---|---|---|---|
| 1 | `bookmark_dao.dart` | Already exists from Phase 1 | SCHEMA §7.2 |
| 2 | `bookmark_repository.dart` | Interface: add, remove, getForFile, isBookmarked | TAD §domain |
| 3 | `bookmark_repository_impl.dart` | Calls DAO methods, wraps in Result | TAD §data |
| 4 | `add_bookmark_use_case.dart` | Validate page range, call repo, log analytics | — |
| 5 | `remove_bookmark_use_case.dart` | Call repo, log analytics | — |
| 6 | `bookmarks_provider.dart` | StreamProvider watching DAO | STATE_MGMT §4.3 |
| 7 | Update `pdf_viewer_screen.dart` | Bookmark toggle button in app bar | UI/UX §viewer |
| 8 | `bookmarks_panel.dart` | List of bookmarks, tap to navigate | UI/UX §viewer |

**Bookmark toggle button logic:**
```dart
// ref.watch(isPageBookmarkedProvider(fileId, currentPage))
// → filled icon if bookmarked, outline if not
// onTap: add or remove bookmark
// Semantics: "Bookmark page 5" / "Remove bookmark from page 5"
```

### Day 3-4: PDF Text Search (Full Stack)

| **Order** | **File** | **Action** |
|---|---|---|
| 1 | `pdf_search_provider.dart` | AsyncNotifierProvider with search(), clearSearch() |
| 2 | `search_panel.dart` | TextField + results count + prev/next buttons |
| 3 | Update viewer | Highlight matches using SfPdfViewer search API |

**Search implementation:**
```dart
// Use SfPdfViewer's built-in search:
//   _pdfViewerController.searchText(query)
// Debounce: 300ms after user stops typing
// Show: "3 of 15 results" with ▲▼ arrows
// Analytics: pdf_search event with results_count
```

### Day 5-6: Integration + Error Handling

```dart
// Handle edge cases:
//   - Search in PDF with no text (scanned/image PDF) → "No searchable text"
//   - Bookmark already exists → toggle off instead of duplicate
//   - PDF opened from external app (share intent) → create temp file entry
//   - File deleted while viewer open → graceful error with "File not found"
```

### Day 7: Gate G2 Check + First Beta Build

```
QUALITY GATE G2 → G3:
□ Open 5 different PDFs of varying size (1MB → 50MB)
□ Night mode + Sepia mode render correctly
□ Zoom in/out smoothly
□ Bookmark 3 pages → close app → reopen → bookmarks persist
□ Search "the" → highlights found, prev/next works
□ Thumbnail panel shows all pages correctly
□ Memory stays under 200MB for 100-page PDF
□ Zero crashes in 15 minutes of continuous use
□ TalkBack can navigate all viewer controls

🎉 MILESTONE: You have a USABLE PDF reader app!
   Consider: flutter build apk → share with friends for feedback
```

---

## 5. PHASE 2 QUALITY GATE

```mermaid
graph TD
    subgraph Tests["✅ Phase 2 Quality Checks"]
        T1["5 PDFs open<br/>without crash"]
        T2["Night/sepia/day<br/>modes work"]
        T3["Bookmarks persist<br/>after restart"]
        T4["Search finds text<br/>prev/next work"]
        T5["Thumbnails panel<br/>shows all pages"]
        T6["RAM < 200MB<br/>on 100 pages"]
        T7["Zero crashes<br/>15 min session"]
    end

    T1 & T2 & T3 & T4 & T5 & T6 & T7 --> PASS{"All pass?"}
    PASS -->|Yes| PHASE3["✅ Begin Phase 3:<br/>PDF Tools"]
    PASS -->|No| FIX["Fix issues<br/>before proceeding"]
    FIX --> Tests

    style PHASE3 fill:#C8E6C9,stroke:#2E7D32
    style FIX fill:#FFCDD2,stroke:#B71C1C
```

---

## 6. PHASE 3 OVERVIEW

### Goal: All 8 PDF Tools Working

```
Week 7: Merge + Split (most requested tools)
Week 8: Compress + Image conversion (high daily usage)
Week 9: Scanner + Encrypt + Watermark (premium feel)
```

### Files Created in Phase 3 (36 files)

| **Tool** | **UseCase** | **Provider** | **Screen** | **Widgets** |
|---|---|---|---|---|
| Merge | `merge_pdfs_uc.dart` | `merge_provider.dart` | `merge_screen.dart` | `file_picker_sheet.dart` |
| Split | `split_pdf_uc.dart` | `split_provider.dart` | `split_screen.dart` | `page_range_selector.dart` |
| Compress | `compress_pdf_uc.dart` | `compress_provider.dart` | `compress_screen.dart` | `quality_selector.dart` |
| Image→PDF | `image_to_pdf_uc.dart` | `image_to_pdf_provider.dart` | `image_to_pdf_screen.dart` | `image_reorder_list.dart` |
| PDF→Image | `pdf_to_image_uc.dart` | `pdf_to_image_provider.dart` | `pdf_to_image_screen.dart` | — |
| Scanner | `scan_to_pdf_uc.dart` | `scanner_provider.dart` | `scanner_screen.dart` | `crop_overlay.dart`, `filter_selector.dart` |
| Encrypt | `encrypt_pdf_uc.dart` | `encrypt_provider.dart` | `encrypt_screen.dart` | `password_input.dart` |
| Watermark | `watermark_uc.dart` | `watermark_provider.dart` | `watermark_screen.dart` | `watermark_preview.dart` |

---

## 7. SPRINT 6: MERGE + SPLIT – DAY-BY-DAY

### Day 1: Tool Operation State (Shared by All Tools)

**Create `lib/domain/entities/tool_operation_state.dart`** – Read: STATE_MANAGEMENT.md §5.4

```dart
// @freezed sealed ToolOperationState:
//   idle() → selecting(files) → processing(progress, status) → success(path) | failure(error)
// This ONE state class is reused by ALL 8 tools
```

**Create `lib/presentation/widgets/tools/progress_overlay.dart`**
```dart
// Reusable overlay: circular progress + percentage + status text + cancel button
// Used by merge, split, compress, convert – all show same progress UI
```

**Create `lib/presentation/widgets/tools/result_screen.dart`**
```dart
// Reusable: "✅ Success!" + file name + size + [Open] [Share] [Done] buttons
// Shows interstitial ad after 3rd tool use (MONETIZATION §4.1)
```

### Day 2-3: Merge Tool (Full Stack)

| **Step** | **File** | **What to Code** | **Spec** |
|---|---|---|---|
| 1 | `merge_pdfs_use_case.dart` | Validate ≥2 files, check daily limit, merge via Syncfusion, log operation | MONETIZATION §3.1, STATE_MGMT §6.2 |
| 2 | `merge_provider.dart` | AsyncNotifier: selectFiles, addFile, removeFile, reorder, merge(), reset() | STATE_MGMT §6.2 |
| 3 | `merge_screen.dart` | File list (ReorderableListView) + add button + merge button | UI/UX §tool-screens |
| 4 | `file_picker_sheet.dart` | Bottom sheet file picker with recent PDFs + system picker | — |

**Merge use case internals (Syncfusion):**
```dart
// PdfDocument merged = PdfDocument();
// for each file:
//   PdfDocument source = PdfDocument(inputBytes: File(path).readAsBytesSync());
//   for each page in source:
//     merged.pages.add().graphics.drawPdfTemplate(...)
//   report progress: (fileIndex / totalFiles)
// Save: File(outputPath).writeAsBytesSync(merged.save());
// IMPORTANT: Run in Isolate for files > 10MB (PERF §isolates)
```

### Day 4-5: Split Tool (Full Stack)

| **Step** | **File** | **What to Code** |
|---|---|---|
| 1 | `split_pdf_use_case.dart` | Parse page range "1-5,8,10-15", extract pages, save each range |
| 2 | `split_provider.dart` | AsyncNotifier: selectFile, setRanges, split(), reset() |
| 3 | `split_screen.dart` | PDF preview + page range input + split button |
| 4 | `page_range_selector.dart` | Text input "1-5, 8, 10-15" with validation |

### Day 6-7: Daily Limit Integration + Test

**Wire daily limit checking into both tools:**
```dart
// Before any tool operation:
// 1. ref.read(premiumStateProvider) → canPerform('merge')?
// 2. If no → show PremiumGate bottom sheet (MONETIZATION §9.2)
// 3. If yes → proceed + log to operation_history after success
// 4. After success → check if interstitial ad should show
```

```
Test checklist:
□ Merge 2 PDFs → output opens correctly
□ Merge 5 PDFs → progress shows, takes < 30s
□ Merge with 50MB total → uses Isolate, no jank
□ Split pages 1-5 from 20-page PDF → correct pages
□ Split "1,3,5" → creates 3 separate files
□ 4th merge in one day → premium gate appears
□ Watch rewarded ad → +1 operation granted
□ Analytics events logged for start/complete/fail
```

---

## 8. SPRINT 7: COMPRESS + CONVERT – DAY-BY-DAY

### Day 1-2: Compress Tool

```dart
// compress_pdf_use_case.dart:
//   Input: filePath, quality (high/medium/low)
//   Process: Syncfusion PDF compression API
//     high → imageQuality: 80, compress fonts
//     medium → imageQuality: 50, compress fonts + remove metadata
//     low → imageQuality: 20, aggressive compression
//   Output: Result<CompressResult> with inputSize, outputSize, savedPercent
//   Run in Isolate for files > 5MB
```

**UI highlight:** Before/after size comparison card with animated percentage

### Day 3-4: Image → PDF Conversion

```dart
// image_to_pdf_use_case.dart:
//   Input: List<String> imagePaths
//   Process:
//     1. For each image → decode → fit to A4 page size
//     2. PdfDocument.pages.add().graphics.drawImage(bitmap, bounds)
//     3. Report progress per image
//   Output: Result<String> outputPath
//   Isolate: always (image processing is heavy)
```

**UI:** Gallery picker → reorderable image list → convert button → result

### Day 5: PDF → Image Export

```dart
// pdf_to_image_use_case.dart:
//   Input: pdfPath, pageNumbers, format (jpg/png), dpi (72/150/300)
//   Process: SfPdfViewer extract pages as images
//   Output: List<String> image paths saved to Pictures/PDFPro/
```

### Day 6-7: Test All Conversion Tools

```
□ Compress 20MB PDF with medium quality → output < 5MB
□ Compress already-small PDF → shows "minimal savings" message
□ Convert 10 photos → PDF with correct order
□ Convert 1 photo → single page PDF
□ Export page 1 as JPG → opens in gallery
□ Export pages 1-5 as PNG → 5 files in Pictures folder
□ Daily limits enforced on all tools
□ Progress overlay shows for operations > 2s
```

---

## 9. SPRINT 8: SCANNER + ENCRYPT – DAY-BY-DAY

### Day 1-3: Document Scanner

| **Component** | **File** | **What** |
|---|---|---|
| Camera | `scanner_screen.dart` | Camera preview with capture button |
| Crop | `crop_overlay.dart` | Draggable corner handles, auto-detect edges |
| Filters | `filter_selector.dart` | Original / B&W / Grayscale / Sharp toggles |
| Multi-page | `scanner_provider.dart` | List of captured pages, add more, reorder |
| Save | `scan_to_pdf_use_case.dart` | Convert captured images → PDF |

**Auto-crop algorithm:**
```dart
// Use edge detection: OpenCV via flutter_opencv package
// Or: manual crop with 4-corner drag handles (simpler, no dependency)
// Perspective correction: transform quadrilateral to rectangle
```

### Day 4-5: Encrypt/Decrypt Tool

```dart
// encrypt_pdf_use_case.dart:
//   Add password: PdfDocument.security.userPassword = password
//   Remove password: load with password → save without
//   Permissions: allowPrint, allowCopy (optional premium features)
```

### Day 6: Watermark Tool

```dart
// watermark_use_case.dart:
//   Text watermark: PdfGraphics.drawString with rotation + opacity
//   Image watermark: PdfGraphics.drawImage with opacity
//   Apply to all pages or specific range
//   Preview: show first page with watermark before applying
```

### Day 7: Phase 3 Gate Check

---

## 10. PHASE 3 QUALITY GATE

```mermaid
graph TD
    subgraph Tools["✅ Phase 3 Quality Checks"]
        M["Merge 5 PDFs<br/>correct output"]
        S["Split page ranges<br/>correct output"]
        C["Compress saves<br/>≥ 50% size"]
        I2P["10 images →<br/>correct PDF"]
        P2I["PDF pages →<br/>JPG files"]
        SCAN["Scan 3 pages<br/>→ clean PDF"]
        ENC["Add + remove<br/>password works"]
        WM["Watermark visible<br/>on all pages"]
        LIMIT["Daily limits<br/>enforced on all"]
        PROGRESS["Progress overlay<br/>on all operations"]
    end

    M & S & C & I2P & P2I & SCAN & ENC & WM & LIMIT & PROGRESS --> GATE{"All pass?"}
    GATE -->|Yes| P4["✅ Begin Phase 4:<br/>PDF Editor"]
    GATE -->|No| FIX2["Fix before<br/>proceeding"]

    style P4 fill:#C8E6C9,stroke:#2E7D32
```

---

## 11. TOOL IMPLEMENTATION PATTERN (REUSABLE TEMPLATE)

### Every tool follows this exact same 7-step pattern:

```mermaid
graph TD
    S1["1⃣ Use Case<br/>domain/usecases/tools/<br/>___tool_use_case.dart"] --> S2["2⃣ Provider<br/>presentation/providers/tools/<br/>___provider.dart"]
    S2 --> S3["3⃣ Screen<br/>presentation/screens/tools/<br/>___screen.dart"]
    S3 --> S4["4⃣ Premium Check<br/>canPerform(operation)?<br/>→ gate or proceed"]
    S4 --> S5["5⃣ Progress UI<br/>ToolOperationState<br/>idle→processing→success"]
    S5 --> S6["6⃣ Result Screen<br/>Open / Share / Done<br/>+ interstitial ad check"]
    S6 --> S7["7⃣ Log + Invalidate<br/>analytics event<br/>ref.invalidate(recentFiles)"]
    
    style S1 fill:#E3F2FD,stroke:#1565C0
    style S3 fill:#FFF3E0,stroke:#E65100
    style S6 fill:#C8E6C9,stroke:#2E7D32
```

### Template Code (Copy for Each Tool)

```dart
// Step 1: Use case (copy and modify)
class ___UseCase {
  final PdfRepository _repo;
  final OperationHistoryDao _opDao;
  
  Future<Result<String>> call({
    required List<String> inputs,
    required void Function(double, String) onProgress,
  }) async {
    try {
      // ... tool-specific logic
      await _opDao.logOperation(type: '___', success: true);
      return Result.success(outputPath);
    } catch (e) {
      return Result.failure(_mapError(e));
    }
  }
}

// Step 2-7: Follow STATE_MANAGEMENT.md §6.2 merge pattern
```

---

## 12. PHASE 2-3 WORKFLOW DIAGRAMS

### Tool Screen User Flow

```mermaid
graph TD
    HOME["Home Screen<br/>tap tool card"] --> CHECK{"Premium<br/>check"}
    CHECK -->|"Free + limit OK"| SELECT["Select files<br/>screen"]
    CHECK -->|"Free + limit hit"| GATE["Premium gate<br/>ad / subscribe"]
    CHECK -->|"Premium"| SELECT
    GATE -->|"Watch ad"| SELECT
    GATE -->|"Subscribe"| PAYWALL["Paywall"] --> SELECT
    
    SELECT --> CONFIG["Configure<br/>(quality, range, etc)"]
    CONFIG --> PROCESS["Processing<br/>overlay + progress"]
    PROCESS --> RESULT{"Success?"}
    RESULT -->|Yes| SUCCESS["Result screen<br/>Open / Share / Done"]
    RESULT -->|No| ERROR["Error state<br/>Retry / Cancel"]
    
    SUCCESS --> AD{"3rd tool use?"}
    AD -->|Yes| INTERSTITIAL["Interstitial ad"] --> HOME2["Return home"]
    AD -->|No| HOME2
    ERROR --> SELECT

    style SUCCESS fill:#C8E6C9,stroke:#2E7D32
    style ERROR fill:#FFCDD2,stroke:#B71C1C
```

---

> **📦 Continue to Part 3** for Phase 4 (Editor + Annotations) and Phase 5 (Monetization + Release + Launch Checklist)
