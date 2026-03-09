# ♿ PDF PRO Editor – Accessibility (A11Y) Specification
## Complete WCAG 2.1 AA Compliance – Extended Edition

**Version:** 7.1.0 | **Last Updated:** March 2026  
**Target:** WCAG 2.1 Level AA | Android TalkBack | Switch Access  
**Source:** Synthesized from enhanced UI/UX (design system), PRD (features), TAD (architecture), and L10N (localization)

---

## 📋 TABLE OF CONTENTS
1. [Accessibility Philosophy](#1-accessibility-philosophy)
2. [WCAG 2.1 AA Compliance Matrix](#2-wcag-21-aa-compliance-matrix)
3. [Semantic Tree Architecture](#3-semantic-tree-architecture)
4. [Screen Reader (TalkBack) Support](#4-screen-reader-talkback-support)
5. [Touch Target & Interaction](#5-touch-target--interaction)
6. [Color & Contrast](#6-color--contrast)
7. [Typography & Readability](#7-typography--readability)
8. [Motion & Reduced Motion](#8-motion--reduced-motion)
9. [Focus Management](#9-focus-management)
10. [Screen-by-Screen A11Y Specs](#10-screen-by-screen-a11y-specs)
11. [A11Y Testing](#11-a11y-testing)
12. [Accessibility Workflow Diagrams](#12-accessibility-workflow-diagrams)

---

## 1. ACCESSIBILITY PHILOSOPHY

### 1.1 Core Principles

| **Principle** | **Commitment** | **Implementation** |
|---|---|---|
| **Perceivable** | All content available to screen readers | `Semantics` widgets on every interactive/informational element |
| **Operable** | All functions via touch, keyboard, switch | ≥48dp touch targets, focus traversal, keyboard shortcuts |
| **Understandable** | Clear language, predictable behavior | Localized labels, consistent navigation, error explanations |
| **Robust** | Works with assistive technologies | Standard Flutter semantics, tested with TalkBack |

### 1.2 Scope & Priorities

| **Priority** | **Items** | **Timeline** |
|---|---|---|
| 🔴 P0 (MVP) | Semantic labels, touch targets ≥48dp, contrast ratios, TalkBack navigation | Sprint 1-7 |
| 🟡 P1 (Post-Launch M1) | Focus order optimization, switch access, haptic feedback | Month 1 |
| 🟢 P2 (Post-Launch M2) | Screen reader announcements, live regions, custom actions | Month 2 |

---

## 2. WCAG 2.1 AA COMPLIANCE MATRIX

### 2.1 Perceivable

| **Criterion** | **Level** | **Requirement** | **Implementation** | **Status** |
|---|---|---|---|---|
| 1.1.1 Non-text content | A | All images have text alternatives | `Semantics(label:)` on icons, images | MVP |
| 1.3.1 Info & relationships | A | Structure conveyed programmatically | `Semantics(header: true)` on section titles | MVP |
| 1.3.4 Orientation | AA | Content not restricted to orientation | Allow portrait + landscape | MVP |
| 1.4.1 Use of color | A | Color is not sole visual means | Icons + text labels, not just color indicators | MVP |
| 1.4.3 Contrast (min) | AA | 4.5:1 text, 3:1 large text | Verified color palette (see Section 6) | MVP |
| 1.4.4 Resize text | AA | Up to 200% without loss | `MediaQuery.textScaleFactor` respected | MVP |
| 1.4.10 Reflow | AA | No horizontal scroll at 320px | Responsive layout with breakpoints | MVP |
| 1.4.11 Non-text contrast | AA | 3:1 for UI components | Buttons, inputs, icons against background | MVP |

### 2.2 Operable

| **Criterion** | **Level** | **Requirement** | **Implementation** | **Status** |
|---|---|---|---|---|
| 2.1.1 Keyboard | A | All functionality via keyboard | Focus traversal, keyboard shortcuts on tablet | P1 |
| 2.4.1 Bypass blocks | A | Skip repeated navigation | `Semantics(sortKey:)` for focus order | P1 |
| 2.4.3 Focus order | A | Logical, meaningful sequence | `FocusTraversalGroup` per screen section | P1 |
| 2.4.6 Headings & labels | AA | Descriptive headings and labels | `Semantics(header: true, label:)` | MVP |
| 2.4.7 Focus visible | AA | Visible focus indicator | Custom focus ring (2dp, primary color) | P1 |
| 2.5.5 Target size | AAA→AA | ≥44×44 CSS px (we target 48dp) | All interactive elements ≥48dp | MVP |

### 2.3 Understandable

| **Criterion** | **Level** | **Requirement** | **Implementation** | **Status** |
|---|---|---|---|---|
| 3.1.1 Language of page | A | Page language identified | `Locale` set on `MaterialApp` | MVP |
| 3.1.2 Language of parts | AA | Different language sections identified | `Semantics(textDirection:)` for RTL | P2 |
| 3.2.1 On focus | A | No context change on focus | No auto-navigation on focus | MVP |
| 3.3.1 Error identification | A | Errors described in text | Error messages via `Semantics(liveRegion: true)` | MVP |
| 3.3.2 Labels or instructions | A | Input fields have labels | `InputDecoration(labelText:)` on all fields | MVP |
| 3.3.3 Error suggestion | AA | Suggest correction | "Storage full – free up {X} MB" | MVP |

### 2.4 Robust

| **Criterion** | **Level** | **Requirement** | **Implementation** | **Status** |
|---|---|---|---|---|
| 4.1.2 Name, role, value | A | All components have name + role | `Semantics` with `label`, `button`, `slider` | MVP |
| 4.1.3 Status messages | AA | Status conveyed without focus | `Semantics(liveRegion: true)` for toasts | P1 |

---

## 3. SEMANTIC TREE ARCHITECTURE

### 3.1 Semantics Widget Usage Rules

| **Element** | **Semantics Required** | **Properties** |
|---|---|---|
| Button | ✅ | `label`, `button: true`, `onTap` |
| Icon (decorative) | `excludeSemantics: true` | — (already labeled by parent) |
| Icon (informational) | ✅ | `label` describing meaning |
| Image (content) | ✅ | `label` describing content |
| Image (decorative) | `excludeSemantics: true` | — |
| Text (heading) | ✅ | `header: true` |
| Text (body) | Auto from `Text()` | — (Flutter auto-exposes) |
| Switch / Toggle | ✅ | `label`, `toggled: true/false` |
| Slider | ✅ | `label`, `value`, `increasedValue`, `decreasedValue` |
| Text field | Auto from `TextField()` | `labelText` in `InputDecoration` |
| List item | ✅ | `label` with full context |
| Progress bar | ✅ | `label`, `value` (percentage) |
| Custom painted widget | ✅ | Must add `Semantics` manually |

### 3.2 Semantic Labeling Patterns

```dart
// ✅ GOOD: Descriptive label with full context
Semantics(
  label: 'report.pdf, 2.3 megabytes, opened 5 minutes ago',
  button: true,
  child: FileTile(file: file),
)

// ❌ BAD: Partial label, no context
Semantics(
  label: 'report.pdf',
  child: FileTile(file: file),
)

// ✅ GOOD: Tool button with state
Semantics(
  label: 'Merge PDFs. 2 of 3 daily uses remaining',
  button: true,
  child: ToolCard(tool: Tool.merge),
)

// ✅ GOOD: Toggle with state
Semantics(
  label: 'Dark mode',
  toggled: isDarkMode,
  child: Switch(value: isDarkMode, onChanged: onChanged),
)

// ✅ GOOD: Progress indicator
Semantics(
  label: 'Merging files, 60 percent complete',
  value: '60%',
  child: LinearProgressIndicator(value: 0.6),
)

// ✅ GOOD: Page indicator
Semantics(
  label: 'Page 5 of 20',
  child: Text('5 / 20'),
)
```

### 3.3 Localized Semantic Labels

```dart
// Always use AppLocalizations for semantic labels
Semantics(
  label: '${file.name}, ${LocaleFormatters.formatFileSize(file.sizeBytes, l10n)}, '
         '${LocaleFormatters.formatRelative(file.lastOpenedAt, l10n)}',
  button: true,
  child: FileTile(file: file),
)
```

---

## 4. SCREEN READER (TALKBACK) SUPPORT

### 4.1 TalkBack Navigation Patterns

| **Gesture** | **Action** | **App Response** |
|---|---|---|
| Swipe right | Next element | Move focus to next semantic node |
| Swipe left | Previous element | Move focus to previous semantic node |
| Double tap | Activate | Trigger `onTap` of focused element |
| Swipe up then right | Next heading | Jump to next `header: true` node |
| Three-finger swipe | Scroll | Scroll list/page |
| Long press | Context menu | Show long-press actions (delete, favorite) |

### 4.2 Announcements & Live Regions

```dart
// Announce state changes without moving focus
class A11yAnnouncer {
  /// Announce a transient message (toast, snackbar)
  static void announce(BuildContext context, String message) {
    SemanticsService.announce(message, Directionality.of(context));
  }

  /// Usage examples:
  /// After saving: announce(context, 'Changes saved successfully')
  /// After merge: announce(context, 'Files merged into output.pdf')
  /// On error: announce(context, 'Error: Storage is full')
  /// Page change: announce(context, 'Page 5 of 20')
}

// Live region for dynamic content
Semantics(
  liveRegion: true, // TalkBack announces changes automatically
  child: Text('$currentPage / $totalPages'),
)
```

### 4.3 Custom Actions for Complex Widgets

```dart
// File tile: multiple actions accessible via TalkBack menu
Semantics(
  label: '${file.name}, ${fileSize}',
  customSemanticsActions: {
    CustomSemanticsAction(label: 'Open'): () => _open(file),
    CustomSemanticsAction(label: 'Add to favorites'): () => _favorite(file),
    CustomSemanticsAction(label: 'Share'): () => _share(file),
    CustomSemanticsAction(label: 'Delete'): () => _delete(file),
  },
  child: FileTile(file: file),
)
```

---

## 5. TOUCH TARGET & INTERACTION

### 5.1 Touch Target Rules

| **Element** | **Minimum Size** | **Recommended** | **Implementation** |
|---|---|---|---|
| Buttons | 48×48 dp | 56×48 dp | `SizedBox(height: 48)` or `minimumSize` in theme |
| Icon buttons | 48×48 dp | 48×48 dp | `IconButton` default is 48dp — ✅ OK |
| List items | 48dp height | 72dp height | `ListTile` default is 56dp — ✅ OK |
| Tab bar items | 48dp height | 48dp | `TabBar` height >= 48 |
| Toolbar buttons | 44×44 dp | 48×48 dp | Editor toolbar items |
| Color swatches | 40×40 dp | 44×44 dp | Color picker circles |
| Checkbox / Radio | 48×48 dp | 48×48 dp | Wrap with `SizedBox` if needed |

### 5.2 Spacing Between Touch Targets

```dart
// Minimum 8dp spacing between adjacent touch targets
// Prevents accidental taps on neighboring elements

// ✅ GOOD: 12dp gap between toolbar buttons
Row(
  children: tools.map((tool) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 6), // 12dp gap
    child: ToolButton(tool: tool, size: 48),
  )).toList(),
)

// ❌ BAD: No gap between touch targets
Row(children: tools.map((t) => ToolButton(tool: t)).toList())
```

### 5.3 Gesture Accessibility

| **Gesture** | **Primary** | **Alternative** | **A11Y Requirement** |
|---|---|---|---|
| Swipe to delete | Swipe left on list item | Long press → Delete button | Both paths available |
| Pinch to zoom | Two-finger pinch | Zoom buttons (+/-) in toolbar | Single-touch alternative |
| Drag to reorder | Long press + drag | "Move up/down" in context menu | Non-drag alternative |
| Pull to refresh | Pull down on list | Refresh button in app bar | Button alternative |
| Double tap to edit | Double tap page | Edit button in toolbar | Single-tap alternative |

---

## 6. COLOR & CONTRAST

### 6.1 Verified Contrast Ratios (from UI/UX spec)

| **Color Pair** | **Light Mode** | **Ratio** | **AA Req** | **Status** |
|---|---|---|---|---|
| Body text on background | `#1C1B1F` on `#FFFBFE` | 15.8:1 | ≥4.5:1 | ✅ Pass |
| Primary button text | `#FFFFFF` on `#0D5BD9` | 6.2:1 | ≥4.5:1 | ✅ Pass |
| Secondary text on background | `#49454E` on `#FFFBFE` | 8.1:1 | ≥4.5:1 | ✅ Pass |
| Error text | `#BA1A1A` on `#FFFBFE` | 7.1:1 | ≥4.5:1 | ✅ Pass |
| Success text | `#006B2D` on `#FFFBFE` | 5.8:1 | ≥4.5:1 | ✅ Pass |
| Disabled text | `#1C1B1F` @ 38% on `#FFFBFE` | 3.2:1 | ≥3:1 (large) | ⚠️ Large text only |
| Icon on surface | `#49454E` on `#FFFBFE` | 8.1:1 | ≥3:1 | ✅ Pass |

| **Color Pair** | **Dark Mode** | **Ratio** | **AA Req** | **Status** |
|---|---|---|---|---|
| Body text on background | `#E6E1E5` on `#1C1B1F` | 12.5:1 | ≥4.5:1 | ✅ Pass |
| Primary button text | `#FFFFFF` on `#4A90E2` | 4.6:1 | ≥4.5:1 | ✅ Pass |
| Body text on AMOLED | `#E6E1E5` on `#000000` | 15.3:1 | ≥4.5:1 | ✅ Pass |

### 6.2 Color-Only Information Prevention

```dart
// ❌ BAD: Error indicated by red color alone
Container(
  color: hasError ? Colors.red : Colors.green,
  child: Text(fileName),
)

// ✅ GOOD: Error indicated by color + icon + text
Row(children: [
  Icon(hasError ? Icons.error : Icons.check_circle,
    color: hasError ? colorScheme.error : colorScheme.primary,
  ),
  Text(hasError ? 'Failed: $fileName' : 'Success: $fileName'),
])
```

---

## 7. TYPOGRAPHY & READABILITY

### 7.1 Dynamic Type Support

```dart
// Respect system text scale factor
class TextScaleHandler {
  /// Cap text scaling to prevent layout overflow
  /// Users with 200% system text size still get functional UI
  static double clampedTextScale(BuildContext context) {
    return MediaQuery.of(context).textScaleFactor.clamp(0.8, 2.0);
  }
}

// Apply in MaterialApp
MaterialApp(
  builder: (context, child) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaleFactor: TextScaleHandler.clampedTextScale(context),
      ),
      child: child!,
    );
  },
)
```

### 7.2 Readability Rules

| **Rule** | **Value** | **Implementation** |
|---|---|---|
| Minimum body text | 14sp | `bodyMedium` in type scale |
| Minimum caption text | 12sp | `labelSmall` in type scale |
| Maximum line length | 80 characters | `ConstrainedBox(maxWidth: 600)` |
| Line height (body) | 1.5× | `TextStyle(height: 1.5)` |
| Paragraph spacing | 16dp | `SizedBox(height: 16)` between paragraphs |
| Font weight for emphasis | SemiBold (600) | Avoid italic for emphasis (harder to read) |

---

## 8. MOTION & REDUCED MOTION

### 8.1 Respecting System Setting

```dart
/// Check if user has enabled "Remove animations" in Android settings
class MotionPreference {
  static bool shouldReduceMotion(BuildContext context) {
    return MediaQuery.of(context).disableAnimations;
  }

  /// Get animation duration respecting user preference
  static Duration duration(BuildContext context, Duration normal) {
    if (shouldReduceMotion(context)) return Duration.zero;
    return normal;
  }
}

// Usage in widgets
AnimatedContainer(
  duration: MotionPreference.duration(context, const Duration(milliseconds: 300)),
  curve: Curves.easeInOut,
  // ...
)
```

### 8.2 Motion Rules

| **Animation** | **Normal** | **Reduced Motion** | **Implementation** |
|---|---|---|---|
| Page transitions | 300ms slide | Instant (0ms) | `MotionPreference.duration()` |
| Loading shimmer | Animated gradient | Static gray placeholder | Check `disableAnimations` |
| Lottie illustrations | Animated loop | Static first frame | `Lottie.animate = !reduced` |
| Floating action button | Scale in 200ms | Immediate appear | Use `if` in animation |
| Bottom sheet slide | 250ms slide up | No transition | `AnimatedContainer` |
| Glassmorphism blur | Fade in 200ms | Immediate | `MotionPreference.duration()` |

---

## 9. FOCUS MANAGEMENT

### 9.1 Focus Order per Screen

```dart
// Define logical focus order using FocusTraversalGroup
class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return FocusTraversalGroup(
      policy: OrderedTraversalPolicy(),
      child: Column(children: [
        // 1. Search bar (first focus)
        FocusTraversalOrder(
          order: const NumericFocusOrder(1),
          child: SearchBar(),
        ),
        // 2. Quick actions grid
        FocusTraversalOrder(
          order: const NumericFocusOrder(2),
          child: QuickActionsGrid(),
        ),
        // 3. Recent files list
        FocusTraversalOrder(
          order: const NumericFocusOrder(3),
          child: RecentFilesList(),
        ),
      ]),
    );
  }
}
```

### 9.2 Focus Management Rules

| **Scenario** | **Focus Action** | **Implementation** |
|---|---|---|
| Dialog opens | Focus first interactive element | `autofocus: true` on first field/button |
| Dialog closes | Return focus to trigger element | `FocusNode.requestFocus()` on previous |
| Bottom sheet opens | Focus sheet content | Auto via Flutter modal |
| Page navigation | Focus first content element | `AutomaticKeepAlive` + initial focus |
| Error appears | Focus error message | `Semantics(liveRegion: true)` + focus |
| Inline edit completes | Focus next logical element | `FocusScope.of(context).nextFocus()` |
| Tool changes in editor | Announce new tool | `A11yAnnouncer.announce()` |

---

## 10. SCREEN-BY-SCREEN A11Y SPECS

### 10.1 Home Screen

| **Element** | **Semantic Label** | **Role** | **Behavior** |
|---|---|---|---|
| Search bar | "Search your files" | Text field | Focus on tap, clear button labeled |
| Tool card (e.g., Merge) | "Merge PDFs. {N} of {M} daily uses remaining" | Button | Announces limit state |
| Recent file tile | "{name}, {size}, opened {time}" | Button | Custom actions: open, favorite, share, delete |
| Empty state | "No recent files. Open a PDF or scan to get started" | Text | "Browse Files" button focused |
| Banner ad | "Advertisement" | Hidden from TalkBack | `excludeSemantics: true` on ad container |

### 10.2 PDF Viewer

| **Element** | **Semantic Label** | **Role** | **Behavior** |
|---|---|---|---|
| Page content | "PDF page {N} of {M}" | Image | Flick to navigate pages |
| Page indicator | "Page {N} of {M}" | Live region | Announces on page change |
| Bookmark button | "Bookmark page {N}" / "Remove bookmark from page {N}" | Toggle button | Toggled state announced |
| Zoom controls | "Zoom in" / "Zoom out" | Button | Alternative to pinch gesture |
| Thumbnails panel | "Thumbnails. {M} pages" | Header + list | Each thumbnail: "Page {N}" button |
| Search field | "Search in PDF" | Text field | Results announced as live region |
| Reading mode | "Reading mode: {Day/Night/Sepia}" | Button | Announces current mode |

### 10.3 PDF Editor

| **Element** | **Semantic Label** | **Role** | **Behavior** |
|---|---|---|---|
| Tool button | "{Tool name}, {active/inactive}" | Toggle | Announces selection |
| Color picker | "Drawing color: {color name}" | Button | Opens color dialog |
| Thickness slider | "Stroke thickness, {value}" | Slider | Increase/decrease via swipe |
| Opacity slider | "Opacity, {value} percent" | Slider | Same as thickness |
| Undo button | "Undo. {N} actions available" | Button | Disabled state announced |
| Redo button | "Redo. {N} actions available" | Button | Disabled state announced |
| Save button | "Save changes" | Button | Announces "Changes saved" |
| Canvas area | "Editor canvas, page {N}" | Image | Announces "Drawing on page {N}" |

### 10.4 Tool Screens (Merge Example)

| **Element** | **Semantic Label** | **Role** | **Behavior** |
|---|---|---|---|
| File list | "{N} files selected for merging" | Header | Updated count announced |
| File item | "{name}, {size}. Drag to reorder." | Draggable | Custom action: "Move up", "Move down", "Remove" |
| Add button | "Add more files" | Button | Opens file picker |
| Merge button | "Merge {N} files" | Button | Disabled if <2 files, state announced |
| Progress | "Merging, {N} percent complete" | Progress | Live region with percentage |
| Result | "Merge complete. File saved as {name}" | Alert | Announced automatically |

### 10.5 Settings

| **Element** | **Semantic Label** | **Role** | **Behavior** |
|---|---|---|---|
| Theme selector | "Theme: {current}. Double tap to change" | Button | Announces selection |
| Language selector | "Language: {current}" | Button | Opens picker |
| App lock switch | "App lock, {on/off}" | Switch | Toggle with state |
| Auto-lock timeout | "Auto-lock after {duration}" | Button | Opens picker |
| Clear data | "Clear all data. Deletes bookmarks and settings" | Button | Confirms action |

---

## 11. A11Y TESTING

### 11.1 Automated Testing

```dart
// test/a11y/semantic_labels_test.dart
group('Accessibility: Semantic Labels', () {
  testWidgets('FileTile has complete semantic label', (tester) async {
    await tester.pumpApp(
      FileTile(file: TestData.sampleFile(name: 'report.pdf', sizeBytes: 2400000)),
    );

    final semantics = tester.getSemantics(find.byType(FileTile));
    expect(semantics.label, contains('report.pdf'));
    expect(semantics.label, contains('2.3')); // MB
    expect(semantics.hasFlag(SemanticsFlag.isButton), isTrue);
  });

  testWidgets('ToolCard announces daily limit', (tester) async {
    await tester.pumpApp(
      ToolCard(tool: Tool.merge),
      overrides: [
        dailyLimitProvider('merge').overrideWith((_) => 1), // 1 remaining
      ],
    );

    final semantics = tester.getSemantics(find.byType(ToolCard));
    expect(semantics.label, contains('Merge'));
    expect(semantics.label, contains('remaining'));
  });

  testWidgets('all interactive elements have minimum touch target', (tester) async {
    await tester.pumpApp(const HomeScreen());

    final buttons = find.byWidgetPredicate((w) =>
      w is ElevatedButton || w is IconButton || w is TextButton);

    for (final button in buttons.evaluate()) {
      final size = tester.getSize(find.byWidget(button.widget));
      expect(size.width, greaterThanOrEqualTo(44));
      expect(size.height, greaterThanOrEqualTo(44));
    }
  });
});
```

### 11.2 Manual Testing Checklist

```markdown
## TalkBack Testing Checklist (Per Screen)

### General
- [ ] Every interactive element reachable via swipe-right
- [ ] Every element has descriptive spoken label
- [ ] Focus order is logical (top→bottom, start→end)
- [ ] No elements skipped or duplicated
- [ ] Custom actions accessible via TalkBack menu

### Specific
- [ ] Errors announced via live region
- [ ] Progress updates announced
- [ ] State changes (toggle, selection) announced
- [ ] Dialogs trap focus within dialog
- [ ] Closing dialog returns focus to trigger

### Device Testing
- [ ] TalkBack ON: complete all core flows
- [ ] Font size 200%: no text truncation or overlap
- [ ] Dark mode + high contrast: all text readable
- [ ] Reduced motion: no animations play
```

### 11.3 Test Count

| **Category** | **Tests** | **Priority** | **Method** |
|---|---|---|---|
| Semantic labels present | 8 | 🔴 P0 | Automated widget test |
| Touch target sizes | 4 | 🔴 P0 | Automated widget test |
| Contrast ratios | 6 | 🔴 P0 | Color value verification |
| Focus order | 5 | 🟡 P1 | Manual TalkBack test |
| Live region announcements | 4 | 🟡 P1 | Manual TalkBack test |
| Dynamic type scaling | 3 | 🟡 P1 | Automated widget test |
| Reduced motion | 2 | 🟢 P2 | Automated widget test |
| **Total** | **32** | | |

---

## 12. ACCESSIBILITY WORKFLOW DIAGRAMS

### 12.1 Semantic Tree for File Tile

```mermaid
graph TD
    subgraph FileTile["File Tile Semantic Node"]
        ROOT["Semantics<br/>role: button<br/>label: 'report.pdf, 2.3 MB,<br/>opened 5 min ago'"]
        ROOT --> ACT1["CustomAction:<br/>'Open'"]
        ROOT --> ACT2["CustomAction:<br/>'Add to favorites'"]
        ROOT --> ACT3["CustomAction:<br/>'Share'"]
        ROOT --> ACT4["CustomAction:<br/>'Delete'"]
    end

    subgraph TalkBack["TalkBack Announces"]
        TB1["Swipe to element:<br/>'report.pdf, 2.3 megabytes,<br/>opened 5 minutes ago.<br/>Button'"]
        TB2["Swipe up for actions:<br/>'Open, Add to favorites,<br/>Share, Delete'"]
    end

    FileTile --> TalkBack

    style ROOT fill:#E3F2FD,stroke:#1565C0
    style TalkBack fill:#C8E6C9,stroke:#2E7D32
```

### 12.2 Focus Flow: Editor Screen

```mermaid
graph LR
    subgraph FocusOrder["Focus Traversal Order"]
        F1["1. Back button"] --> F2["2. Title 'Edit PDF'"]
        F2 --> F3["3. Save button"]
        F3 --> F4["4. Undo button"]
        F4 --> F5["5. Redo button"]
        F5 --> F6["6. Tool: Highlight"]
        F6 --> F7["7. Tool: Draw"]
        F7 --> F8["8. Tool: Text"]
        F8 --> F9["9. Tool: Image"]
        F9 --> F10["10. Tool: Signature"]
        F10 --> F11["11. Canvas area"]
        F11 --> F12["12. Page indicator"]
    end

    style F1 fill:#E3F2FD,stroke:#1565C0
    style F11 fill:#FFF3E0,stroke:#E65100
    style F12 fill:#C8E6C9,stroke:#2E7D32
```

### 12.3 A11Y Decision Tree

```mermaid
graph TD
    ELEMENT["New UI Element"] --> TYPE{"Interactive?"}
    
    TYPE -->|Yes| BUTTON{"Is it a<br/>standard widget?"}
    BUTTON -->|Yes| AUTO["Flutter handles<br/>semantics automatically<br/>(Button, TextField, Switch)"]
    BUTTON -->|No| MANUAL["Add Semantics widget<br/>label + role + actions"]
    
    TYPE -->|No| CONTENT{"Informational?"}
    CONTENT -->|Yes| DESCRIBE["Add Semantics<br/>with descriptive label"]
    CONTENT -->|No| DECORATIVE["excludeSemantics: true<br/>(decorative only)"]

    MANUAL --> SIZE{"Size ≥ 48dp?"}
    SIZE -->|Yes| CONTRAST{"Contrast ≥ 4.5:1?"}
    SIZE -->|No| FIX_SIZE["Wrap in SizedBox<br/>min 48×48"]
    FIX_SIZE --> CONTRAST
    
    CONTRAST -->|Yes| MOTION{"Has animation?"}
    CONTRAST -->|No| FIX_COLOR["Adjust colors<br/>per palette"]
    FIX_COLOR --> MOTION
    
    MOTION -->|Yes| REDUCE["Check<br/>disableAnimations"]
    MOTION -->|No| DONE["✅ A11Y compliant"]
    REDUCE --> DONE

    AUTO --> DONE

    style DONE fill:#C8E6C9,stroke:#2E7D32
    style DECORATIVE fill:#F5F5F5,stroke:#9E9E9E
```

### 12.4 Text Scaling Impact

```mermaid
graph TD
    subgraph Scale100["100% Text Scale (Default)"]
        S1_TITLE["Title: 22sp"]
        S1_BODY["Body: 14sp"]
        S1_CAPTION["Caption: 12sp"]
        S1_LAYOUT["Layout: Normal"]
    end

    subgraph Scale150["150% Text Scale"]
        S2_TITLE["Title: 33sp"]
        S2_BODY["Body: 21sp"]
        S2_CAPTION["Caption: 18sp"]
        S2_LAYOUT["Layout: Reflowed<br/>wider buttons,<br/>taller list items"]
    end

    subgraph Scale200["200% Text Scale (Max)"]
        S3_TITLE["Title: 44sp"]
        S3_BODY["Body: 28sp"]
        S3_CAPTION["Caption: 24sp"]
        S3_LAYOUT["Layout: Single column<br/>scrollable content<br/>no horizontal overflow"]
    end

    Scale100 -->|"System setting"| Scale150 -->|"System setting"| Scale200

    style Scale100 fill:#C8E6C9,stroke:#2E7D32
    style Scale150 fill:#FFF9C4,stroke:#F57F17
    style Scale200 fill:#FFCDD2,stroke:#B71C1C
```
