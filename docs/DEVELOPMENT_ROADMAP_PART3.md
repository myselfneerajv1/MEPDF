# 🏗️ PDF PRO Editor – ULTRA DETAILED Development Roadmap
## Part 3: Phase 4 (Editor) + Phase 5 (Release) + Launch Checklist

**Version:** 8.0.0 | **March 2026**  
**Part 3 of 3** | Covers Weeks 10–14, Sprints 9–13

---

## 📋 PART 3 CONTENTS
1. [Phase 4 Overview: PDF Editor](#1-phase-4-overview)
2. [Sprint 9: Highlight + Freehand Draw](#2-sprint-9-highlight--freehand-draw)
3. [Sprint 10: Text + Images + Shapes](#3-sprint-10-text--images--shapes)
4. [Sprint 11: Signatures + Undo/Redo + Auto-Save](#4-sprint-11-signatures--undoredo)
5. [Phase 4 Quality Gate](#5-phase-4-quality-gate)
6. [Phase 5 Overview: Monetization + Release](#6-phase-5-overview)
7. [Sprint 12: Ads + IAP + Premium Gate](#7-sprint-12-ads--iap--premium-gate)
8. [Sprint 13: L10N + A11Y + ASO + Launch](#8-sprint-13-l10n--a11y--aso--launch)
9. [Final Launch Checklist (60 Items)](#9-final-launch-checklist)
10. [Post-Launch Week 1-4 Plan](#10-post-launch-plan)
11. [Complete Project Analytics Timeline](#11-analytics-integration-timeline)
12. [Master Timeline Diagram](#12-master-timeline-diagram)

---

## 1. PHASE 4 OVERVIEW

### Goal: Full Annotation Editor – Draw, Write, Sign on PDFs

| **Sprint** | **Deliverable** | **Files Created** |
|---|---|---|
| S9 | Highlight text + freehand drawing + eraser + colors | 10 files |
| S10 | Text notes + image insertion + shapes (rect/circle/arrow) | 8 files |
| S11 | Signature pad + saved signatures + undo/redo + auto-save | 8 files |

### Editor Architecture Key Decisions

| **Decision** | **Choice** | **Rationale** |
|---|---|---|
| Drawing engine | `CustomPainter` on overlay | Full control, no dependency |
| Annotation storage | JSON in Drift `annotations` table | Flexible schema (6 annotation types) |
| Render mode | Overlay on SfPdfViewer | Annotations float above PDF pages |
| Save mode | Flatten annotations into PDF on save | Standard PDF output (works in any reader) |
| Undo/redo | Stack-based (from STATE_MANAGEMENT.md §6.3) | Simple, predictable, memory-efficient |

---

## 2. SPRINT 9: HIGHLIGHT + FREEHAND DRAW – DAY-BY-DAY

### Day 1: Editor Screen Shell

| **File** | **What** | **Spec** |
|---|---|---|
| `pdf_editor_screen.dart` | Scaffold: PDF viewer + annotation overlay + bottom toolbar | UI/UX §editor |
| `editor_toolbar.dart` | Tool buttons: highlight, draw, text, image, signature, shape, eraser | UI/UX §editor |
| `editor_provider.dart` | AsyncNotifier: activeTool, toolConfig, isDirty, currentAnnotations | STATE_MGMT §5.3 |

**Editor screen structure:**
```dart
Stack(children: [
  SfPdfViewer(document),           // Base PDF
  AnnotationOverlay(annotations),   // CustomPainter for existing annotations
  if (isDrawing) DrawingCanvas(),    // Active drawing CustomPainter
  EditorToolbar(),                   // Bottom toolbar
])
```

### Day 2-3: Highlight Tool

```dart
// How highlighting works:
// 1. User selects "Highlight" tool from toolbar
// 2. User taps and drags over text on PDF
// 3. SfPdfViewer.onTextSelectionChanged → get selected text bounds
// 4. Create AnnotationEntity(type: highlight, rects: selectedBounds, color: yellow)
// 5. AnnotationOverlay draws semi-transparent rectangles
// 6. Save to DB via annotationDao.insert()
```

**Create `lib/presentation/widgets/editor/annotation_overlay.dart`**
```dart
// CustomPainter that renders all annotations for current page
// Switch on annotation.type:
//   highlight → drawRect with 40% opacity
//   freehand → drawPath from points
//   text → drawParagraph
//   image → drawImage
//   shape → drawRect/Oval/Line
```

### Day 4-5: Freehand Drawing

```dart
// How freehand drawing works:
// 1. User selects "Draw" tool
// 2. GestureDetector captures onPanStart/Update/End
// 3. Collect List<Offset> points during pan
// 4. CustomPainter draws Path through points with current color/thickness
// 5. On pan end → create AnnotationEntity(type: freehand, points: serialized)
// 6. Push EditorAction.addAnnotation to undo stack
```

**Create `lib/presentation/widgets/editor/drawing_canvas.dart`**
```dart
// Handles active drawing with GestureDetector + CustomPainter
// Uses: toolConfig.color, toolConfig.strokeWidth, toolConfig.opacity
```

### Day 6: Color Picker + Eraser

**Create `lib/presentation/widgets/editor/color_picker.dart`**
```dart
// Grid of 12 preset colors + custom color picker
// Includes: stroke width slider (1-10 dp) + opacity slider (20-100%)
// Read: UI/UX §editor-tools for exact colors and sizes
```

**Eraser implementation:**
```dart
// Eraser is NOT a drawing tool – it's a delete tool
// On tap: check if any annotation contains tap point
// If yes: remove that annotation + push EditorAction.removeAnnotation
// Visual: show crosshair cursor when eraser active
```

### Day 7: Test Editor Basics

```
□ Select highlight → drag over text → yellow highlight appears
□ Change highlight color to green → new highlight is green
□ Select draw → draw on page → line appears with chosen color
□ Change stroke width → draw thicker/thinner line
□ Select eraser → tap annotation → it disappears
□ Navigate to page 2 → annotations from page 1 not shown
□ Navigate back to page 1 → annotations still there
□ Close and reopen → all annotations persisted in DB
```

---

## 3. SPRINT 10: TEXT + IMAGES + SHAPES – DAY-BY-DAY

### Day 1-2: Text Note Tool

```dart
// Flow:
// 1. User taps "Text" tool → taps on page location
// 2. Show text input dialog (TextField + font size + color picker)
// 3. User types text → taps "Done"
// 4. Create AnnotationEntity(type: text_note, position, text, fontSize, color)
// 5. Render on overlay as positioned Text widget
// 6. Allow drag to reposition after creation
```

### Day 3-4: Image Insertion

```dart
// Flow:
// 1. User taps "Image" tool → image picker opens (gallery or camera)
// 2. Selected image shown with resize handles on page
// 3. User drags to position, pinch to resize
// 4. On confirm: save image to app directory, store path in annotation
// 5. AnnotationEntity(type: image, imagePath, bounds: Rect)
```

### Day 5-6: Shape Tools

```dart
// Shapes: Rectangle, Circle/Ellipse, Line, Arrow
// Flow:
// 1. User selects shape type from sub-menu
// 2. Drag on page: start point → end point defines bounds
// 3. CustomPainter draws shape with current color + stroke width
// 4. Filled vs outline option in toolConfig
// Arrow: line with triangle head at end point
```

### Day 7: Integration Test

```
□ Add text note → edit by double-tap → text updates
□ Insert photo → resize → position correctly
□ Draw rectangle → outline appears with correct color
□ Draw arrow → points from start to end
□ Mix: highlight + draw + text + shape on same page → all render
□ Save → close → reopen → ALL annotations preserved
□ 10 annotations on one page → scrolling still smooth (60fps)
```

---

## 4. SPRINT 11: SIGNATURES + UNDO/REDO – DAY-BY-DAY

### Day 1-2: Signature Pad

**Create `lib/presentation/widgets/editor/signature_pad.dart`**
```dart
// Full-screen modal with:
//   - Draw tab: freehand signature on white canvas
//   - Type tab: TextField → render as cursive font
//   - Upload tab: pick image → crop to signature
// Output: image bytes saved to app directory
// Save option: "Save for future use" checkbox
```

**Create `lib/data/database/daos/signature_dao.dart`**
```dart
// CRUD for saved signatures (max 2 free, 10 premium)
// Queries: getAll(), insert(), delete(), count()
```

### Day 3-4: Undo/Redo System

**Create `lib/presentation/providers/editor/undo_redo_provider.dart`** – Read: STATE_MGMT §6.3
```dart
// Stack-based: undoStack + redoStack
// push(action) → add to undo, clear redo
// undo() → pop undo, push to redo, return action to reverse
// redo() → pop redo, push to undo, return action to reapply
// EditorAction: addAnnotation | removeAnnotation | modifyAnnotation
```

**Wire into editor:**
```dart
// Every annotation add/remove/modify → push to undo stack
// Undo button: disabled when stack empty, badge shows count
// Redo button: disabled when stack empty
// Semantics: "Undo. 5 actions available" (ACCESSIBILITY §10.3)
```

### Day 5: Auto-Save

```dart
// auto_save_provider.dart:
// Watch editorDirtyProvider(path)
// When dirty == true → start 30-second timer
// When timer fires → save all annotations to DB + flatten into PDF
// Reset timer on each new edit
// Show subtle "Saving..." indicator in toolbar
// On save complete: update isDirty = false
```

### Day 6: Save Confirmation Dialog

```dart
// When user taps back button with unsaved changes:
// Show dialog: "Save changes?" → [Discard] [Save] [Cancel]
// Discard: pop without saving
// Save: save then pop
// Cancel: stay in editor
// WillPopScope / PopScope handles system back button
```

### Day 7: Full Editor Test

```
□ Create 3 highlights, 2 drawings, 1 text, 1 signature → all render
□ Undo 3 times → last 3 annotations removed
□ Redo 2 times → 2 annotations restored
□ Auto-save triggers after 30s of inactivity
□ Press back with unsaved changes → confirmation dialog
□ Save → close → reopen → ALL annotations exactly as saved
□ Saved signature appears in signature list for reuse
□ Free user: can save max 2 signatures
□ Premium user: can save up to 10
```

---

## 5. PHASE 4 QUALITY GATE

```mermaid
graph TD
    subgraph EditorGate["✅ Phase 4 Quality Checks"]
        H["Highlight works<br/>on any PDF"]
        D["Draw with colors<br/>and thickness"]
        T["Text notes<br/>add/edit/delete"]
        I["Image insert<br/>resize + position"]
        SH["All 4 shapes<br/>draw correctly"]
        SIG["Signature create<br/>save and reuse"]
        UR["Undo/redo<br/>10 actions deep"]
        AS["Auto-save<br/>every 30s"]
        PERSIST["Close → reopen<br/>all annotations<br/>preserved"]
        PERF_E["10 annotations<br/>60fps scrolling"]
    end

    H & D & T & I & SH & SIG & UR & AS & PERSIST & PERF_E --> GATE4{"All pass?"}
    GATE4 -->|Yes| P5["✅ Begin Phase 5:<br/>Monetization + Release"]
    GATE4 -->|No| FIX4["Fix issues"]

    style P5 fill:#C8E6C9,stroke:#2E7D32
```

---

## 6. PHASE 5 OVERVIEW

### Goal: Monetize, Polish, and Ship to Play Store

| **Sprint** | **Focus** | **Outcome** |
|---|---|---|
| S12 | AdMob + Play Billing + Premium Gate + Daily Limits | Revenue-ready |
| S13 | L10N + A11Y audit + Play Store listing + Launch | 🚀 PUBLISHED! |

---

## 7. SPRINT 12: ADS + IAP + PREMIUM GATE – DAY-BY-DAY

### Day 1-2: AdMob Integration – Read: MONETIZATION_IAP.md §4

| **Step** | **Task** |
|---|---|
| 1 | Add `google_mobile_ads` to pubspec |
| 2 | Initialize in `main.dart` before `runApp` |
| 3 | Create `ad_service.dart` with banner/interstitial/rewarded |
| 4 | Add banner to home screen + file browser (free users only) |
| 5 | Wire interstitial after every 3rd tool use |
| 6 | Wire rewarded ad in premium gate bottom sheet |
| 7 | Add test ad IDs → verify on device |

### Day 3-4: Play Billing – Read: MONETIZATION_IAP.md §5-6

| **Step** | **Task** |
|---|---|
| 1 | Add `in_app_purchase` to pubspec |
| 2 | Create products in Play Console (3 products) |
| 3 | Create `billing_service.dart` → query products → handle purchase stream |
| 4 | Create `premium_state_provider.dart` → keep alive, check DB + Hive |
| 5 | Wire `onPurchaseVerified` → save to DB → invalidate provider |
| 6 | Create `paywall_screen.dart` → product cards + subscribe buttons |

### Day 5-6: Premium Gate + Daily Limits

| **Step** | **Task** |
|---|---|
| 1 | Create `premium_gate.dart` widget |
| 2 | Wrap every tool action button with PremiumGate |
| 3 | Create `daily_limit_service.dart` → check/grant/reset |
| 4 | Wire rewarded ad → grant bonus → refresh provider |
| 5 | Add "Restore Purchases" button in Settings |

### Day 7: Full Monetization Test

```
□ Banner ads show on home (free user) → hide for premium
□ Interstitial shows after 3rd tool use → not during operations
□ Rewarded ad → watch full → +1 operation granted
□ Daily limit: use merge 3 times → 4th blocked → gate shows
□ Tap subscribe → Play Store dialog → purchase completes
□ After purchase: ads disappear, limits removed
□ Restore purchases: finds previous subscription
□ Midnight: daily counters reset (test by changing device time)
```

---

## 8. SPRINT 13: L10N + A11Y + ASO + LAUNCH – DAY-BY-DAY

### Day 1-2: Localization – Read: L10N_localization.md

```
□ Enable l10n in pubspec.yaml (generate: true)
□ Create app_en.arb with ALL strings (~200 keys)
□ Create app_hi.arb with Hindi translations
□ Replace every hardcoded string with AppLocalizations.of(context).key
□ Test: switch to Hindi → all text in Hindi
□ Test: RTL (if adding Arabic later) → layout mirrors correctly
```

### Day 3-4: Accessibility Audit – Read: ACCESSIBILITY_A11Y.md

```
□ Add Semantics labels to ALL interactive elements
□ Run TalkBack → navigate every screen via swipe
□ Verify: all buttons ≥ 48dp touch target
□ Verify: all text passes 4.5:1 contrast ratio
□ Verify: font scale 200% → no text cutoff
□ Verify: "Reduce animations" → no animations play
□ Fix any TalkBack navigation issues found
```

### Day 5-6: Play Store Listing – Read: RELEASE_ASO.md

```
□ Create 8 screenshots (device frame + captions)
□ Create feature graphic (1024×500)
□ Write short description (80 chars) with keywords
□ Write full description (4000 chars) with sections
□ Complete content rating questionnaire
□ Complete data safety form (ads SDK + no PII)
□ Set pricing: Free (contains ads, in-app purchases)
□ Replace test ad IDs with PRODUCTION ad IDs
□ flutter build appbundle --release → upload to Play Console
```

### Day 7: LAUNCH 🚀

```
□ Upload AAB to internal testing → test on 2 devices
□ Promote to closed beta → invite 10-20 testers
□ Wait 24 hours → check crash reports
□ If crash rate < 2%: promote to production (5% rollout)
□ Monitor 24 hours → expand to 25% → 50% → 100%
□ 🎉 APP IS LIVE ON PLAY STORE!
```

---

## 9. FINAL LAUNCH CHECKLIST (60 ITEMS)

### Technical (20 items)
| # | Check | Status |
|---|---|---|
| 1 | `flutter build appbundle --release` succeeds | ☐ |
| 2 | APK size < 25MB (arm64 split) | ☐ |
| 3 | All test ad IDs replaced with production IDs | ☐ |
| 4 | IAP product IDs match Play Console | ☐ |
| 5 | `kDebugMode` guards on all debug logging | ☐ |
| 6 | ProGuard/R8 minification enabled | ☐ |
| 7 | No `print()` statements in release code | ☐ |
| 8 | Database migration v1 tested (fresh install) | ☐ |
| 9 | Crash on API 24 (Android 7) tested | ☐ |
| 10 | Crash on API 34 (Android 14) tested | ☐ |
| 11 | Scoped storage permissions work (Android 11+) | ☐ |
| 12 | App runs on 2GB RAM device without OOM | ☐ |
| 13 | Cold start < 3 seconds on budget device | ☐ |
| 14 | PDF open < 2 seconds for 10-page file | ☐ |
| 15 | All tool operations complete without crash | ☐ |
| 16 | Editor: save and reload preserves all annotations | ☐ |
| 17 | Undo/redo works for 20+ sequential actions | ☐ |
| 18 | App lock PIN + biometric works | ☐ |
| 19 | Deep links / file share intent works | ☐ |
| 20 | Landscape mode doesn't break any screen | ☐ |

### Play Console (20 items)
| # | Check | Status |
|---|---|---|
| 21 | App icon 512×512 uploaded | ☐ |
| 22 | Feature graphic 1024×500 uploaded | ☐ |
| 23 | 8 phone screenshots uploaded | ☐ |
| 24 | Short description (80 chars) | ☐ |
| 25 | Full description (4000 chars) | ☐ |
| 26 | Category: Productivity | ☐ |
| 27 | Content rating: Everyone | ☐ |
| 28 | Target audience: 13+ | ☐ |
| 29 | Data safety form complete | ☐ |
| 30 | Privacy policy URL set | ☐ |
| 31 | App signing key in Play App Signing | ☐ |
| 32 | In-app products created and activated | ☐ |
| 33 | Subscription base plans configured | ☐ |
| 34 | Free trial periods set (3-day / 7-day) | ☐ |
| 35 | Grace period set (7 days) | ☐ |
| 36 | Country & pricing configured | ☐ |
| 37 | Internal testing track tested | ☐ |
| 38 | Closed beta tested (10 users) | ☐ |
| 39 | Open beta considered | ☐ |
| 40 | Staged rollout starting at 5% | ☐ |

### Polish (20 items)
| # | Check | Status |
|---|---|---|
| 41 | All strings localized (English + Hindi) | ☐ |
| 42 | TalkBack navigates all screens | ☐ |
| 43 | All touch targets ≥ 48dp | ☐ |
| 44 | Contrast ratios pass WCAG AA | ☐ |
| 45 | Font scale 200% doesn't break layout | ☐ |
| 46 | Dark mode looks correct on all screens | ☐ |
| 47 | AMOLED mode: true black backgrounds | ☐ |
| 48 | Empty states: all screens have illustrations | ☐ |
| 49 | Error states: all show retry button | ☐ |
| 50 | Loading states: all show skeleton/shimmer | ☐ |
| 51 | Animations respect "reduce motion" setting | ☐ |
| 52 | In-app review prompt configured | ☐ |
| 53 | "What's New" dialog for first launch | ☐ |
| 54 | About screen: version, licenses, contact | ☐ |
| 55 | Recycle bin: delete/restore works | ☐ |
| 56 | Share: share PDF to other apps works | ☐ |
| 57 | Open from: receive PDF from other apps works | ☐ |
| 58 | Analytics: all 78 events logging correctly | ☐ |
| 59 | Dev dashboard: accessible via 7× version tap | ☐ |
| 60 | README.md updated with build instructions | ☐ |

---

## 10. POST-LAUNCH PLAN

### Week 1: Monitor

| **Day** | **Task** | **Metric** |
|---|---|---|
| Day 1 | Watch crash reports + ANR rate | < 2% crash, < 0.5% ANR |
| Day 2 | Read first reviews, respond | Template responses ready |
| Day 3 | Expand rollout 5% → 25% | If metrics healthy |
| Day 5 | Expand 25% → 50% | If still healthy |
| Day 7 | Expand 50% → 100% | Full rollout |

### Week 2-4: Iterate

| **Week** | **Focus** |
|---|---|
| Week 2 | Fix any Day-1 bugs, release v1.0.1 hotfix |
| Week 3 | ASO optimization: A/B test icon + screenshots |
| Week 4 | Plan v1.1.0: one new feature based on user feedback |

---

## 11. ANALYTICS INTEGRATION TIMELINE

### When to Add Each Analytics Event During Development

| **Phase** | **Events to Add** | **Total** |
|---|---|---|
| Phase 1 | `app_launch_cold`, `app_launch_warm`, `app_background` | 3 |
| Phase 2 | `pdf_open_*`, `pdf_close`, `pdf_bookmark_*`, `pdf_search`, `pdf_reading_mode` | 10 |
| Phase 3 | `tool_*_start`, `tool_*_complete`, `tool_*_fail` (×8 tools) | 24 |
| Phase 4 | `editor_*` events (open, annotation, save, undo) | 10 |
| Phase 5 | `premium_*`, `settings_*`, `error_*`, `perf_*` | 31 |
| **Total** | | **78 events** |

---

## 12. MASTER TIMELINE DIAGRAM

```mermaid
gantt
    title PDF PRO Editor – Development Timeline
    dateFormat YYYY-MM-DD
    axisFormat %b %d

    section Phase 0 Setup
    Flutter project + folders     :p0a, 2026-04-01, 2d
    Core utilities + Result       :p0b, after p0a, 2d
    Theme system                  :p0c, after p0b, 2d
    Gate G0 check                 :milestone, after p0c, 0d

    section Phase 1 Core
    Drift DB + all tables         :p1a, after p0c, 3d
    DAOs + Hive + Analytics       :p1b, after p1a, 2d
    Navigation + file scanner     :p1c, after p1b, 3d
    Home + browser screens        :p1d, after p1c, 3d
    Settings screen               :p1e, after p1d, 2d
    Gate G1 check                 :milestone, after p1e, 0d

    section Phase 2 Reader
    Basic PDF viewer              :p2a, after p1e, 5d
    Reading modes + zoom          :p2b, after p2a, 5d
    Bookmarks + search            :p2c, after p2b, 5d
    Gate G2 check                 :milestone, after p2c, 0d

    section Phase 3 Tools
    Merge + Split                 :p3a, after p2c, 5d
    Compress + Convert            :p3b, after p3a, 5d
    Scanner + Encrypt + Watermark :p3c, after p3b, 5d
    Gate G3 check                 :milestone, after p3c, 0d

    section Phase 4 Editor
    Highlight + Draw + Eraser     :p4a, after p3c, 5d
    Text + Image + Shapes         :p4b, after p4a, 5d
    Signatures + Undo + AutoSave  :p4c, after p4b, 5d
    Gate G4 check                 :milestone, after p4c, 0d

    section Phase 5 Release
    AdMob + Play Billing          :p5a, after p4c, 4d
    Premium gate + limits         :p5b, after p5a, 3d
    L10N + A11Y audit             :p5c, after p5b, 4d
    Play Store listing + upload   :p5d, after p5c, 3d
    LAUNCH                        :milestone, after p5d, 0d
```

```mermaid
graph LR
    subgraph Week1to3["Weeks 1-3"]
        SETUP["⚡ Setup"] --> CORE["🏗️ Core"]
    end
    subgraph Week4to6["Weeks 4-6"]
        CORE --> READER["📖 Reader"]
    end
    subgraph Week7to9["Weeks 7-9"]
        READER --> TOOLS["🔧 Tools"]
    end
    subgraph Week10to12["Weeks 10-12"]
        TOOLS --> EDITOR["✏️ Editor"]
    end
    subgraph Week13to14["Weeks 13-14"]
        EDITOR --> RELEASE["🚀 Release"]
    end

    READER -.->|"BETA milestone"| BETA["📦 Beta APK"]
    RELEASE -.->|"LAUNCH"| LIVE["🎉 Play Store"]

    style BETA fill:#FFF9C4,stroke:#F57F17
    style LIVE fill:#FFD700,stroke:#B8860B
```

---

> **🎯 You now have the complete micro-detailed development roadmap across 3 files:**
> - **Part 1:** Philosophy + Phases 0-1 + Workflow Diagrams
> - **Part 2:** Phases 2-3 (Reader + 8 Tools)
> - **Part 3:** Phases 4-5 (Editor + Release) + 60-Item Launch Checklist
