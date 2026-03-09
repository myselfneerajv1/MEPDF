# 🌍 PDF PRO Editor – Localization & Internationalization Specification
## Complete L10N/I18N Architecture – Extended Edition

**Version:** 7.1.0 | **Last Updated:** March 2026  
**Context:** Offline-first Flutter app | Play Store global distribution | India-first market  
**Source:** Synthesized from enhanced PRD (market strategy), TAD (architecture), UI/UX (typography), and error handling (user messages)

---

## 📋 TABLE OF CONTENTS
1. [Localization Strategy](#1-localization-strategy)
2. [Target Languages & Market Priority](#2-target-languages--market-priority)
3. [Flutter L10N Setup](#3-flutter-l10n-setup)
4. [Complete String Catalog](#4-complete-string-catalog)
5. [Pluralization & Gender](#5-pluralization--gender)
6. [Date, Time & Number Formatting](#6-date-time--number-formatting)
7. [RTL (Right-to-Left) Support](#7-rtl-right-to-left-support)
8. [Dynamic Content & Error Messages](#8-dynamic-content--error-messages)
9. [App Store Listing Localization](#9-app-store-listing-localization)
10. [Translation Workflow & Quality](#10-translation-workflow--quality)
11. [Testing Localization](#11-testing-localization)
12. [Accessibility & Locale Interaction](#12-accessibility--locale-interaction)
13. [Implementation Roadmap](#13-implementation-roadmap)
14. [Localization Workflow Diagrams](#14-localization-workflow-diagrams)

---

## 1. LOCALIZATION STRATEGY

### 1.1 Core Principles

| **Principle** | **Rule** | **Rationale** |
|---|---|---|
| **Zero hardcoded strings** | Every user-visible string uses `AppLocalizations` | Enables translation without code changes |
| **English as source of truth** | `app_en.arb` is the canonical file; all others translate from it | Single source prevents drift between languages |
| **Locale follows system** | Default to device locale; user can override in Settings | Respects user's device configuration |
| **Graceful fallback** | Missing translation → English → key name | App never shows raw key or crashes |
| **Offline translations** | All strings bundled in APK, no network fetch | Matches offline-first philosophy |
| **Design for expansion** | UI accommodates 2× string length (German) and RTL (Arabic) | Prevents layout breaks when adding languages |

### 1.2 Cost Strategy (₹0 Budget)

| **Phase** | **Languages** | **Method** | **Cost** |
|---|---|---|---|
| MVP Launch | English only | Developer writes | ₹0 |
| Post-Launch Month 1 | Hindi | Developer + community | ₹0 |
| Post-Launch Month 2 | Spanish, Portuguese | Community contributors via GitHub | ₹0 |
| Post-Launch Month 3 | Arabic, French, German | Community + AI-assisted (review required) | ₹0 |
| Growth Phase | 10+ languages | Crowdin free tier (open-source) | ₹0 |

---

## 2. TARGET LANGUAGES & MARKET PRIORITY

### 2.1 Language Priority Matrix

| **Priority** | **Language** | **Code** | **Script** | **Direction** | **Market** | **Users (est.)** |
|---|---|---|---|---|---|---|
| 🔴 P0 (MVP) | English | `en` | Latin | LTR | Global | 100% |
| 🔴 P1 | Hindi | `hi` | Devanagari | LTR | India (#1 market) | 600M+ |
| 🟡 P2 | Spanish | `es` | Latin | LTR | LATAM | 550M+ |
| 🟡 P2 | Portuguese (BR) | `pt` | Latin | LTR | Brazil | 220M+ |
| 🟡 P2 | Arabic | `ar` | Arabic | **RTL** | MENA | 400M+ |
| 🟡 P3 | French | `fr` | Latin | LTR | Africa/Europe | 300M+ |
| 🟡 P3 | German | `de` | Latin | LTR | Europe (longest words) | 130M+ |
| 🟢 P4 | Indonesian | `id` | Latin | LTR | Indonesia (#4 Android) | 270M+ |
| 🟢 P4 | Japanese | `ja` | CJK | LTR | Japan | 125M+ |
| 🟢 P4 | Korean | `ko` | Hangul | LTR | Korea | 77M+ |
| 🟢 P4 | Chinese (Simplified) | `zh` | CJK | LTR | China (alt stores) | 1B+ |
| 🟢 P4 | Turkish | `tr` | Latin | LTR | Turkey | 85M+ |
| 🟢 P4 | Russian | `ru` | Cyrillic | LTR | Russia/CIS | 250M+ |

### 2.2 Font Requirements per Script

| **Script** | **Font** | **Weight** | **Bundled?** | **Size** |
|---|---|---|---|---|
| Latin (en, es, pt, fr, de, id, tr) | Inter | Regular, SemiBold, Bold | ✅ Yes | ~300KB |
| Devanagari (hi) | Noto Sans Devanagari | Regular, Bold | ✅ Yes (P1) | ~150KB |
| Arabic (ar) | Noto Sans Arabic | Regular, Bold | ✅ Yes (P2) | ~120KB |
| CJK (ja, zh, ko) | Noto Sans CJK | Regular, Bold | ❌ No (dynamic) | ~15MB each |
| Cyrillic (ru) | Inter (has Cyrillic) | Regular, SemiBold, Bold | ✅ Already bundled | 0 extra |

> [!IMPORTANT]
> CJK fonts are too large to bundle (~15MB each). Use `google_fonts` package with **on-demand caching** – download once, cache permanently. For MVP (English-only), this has zero impact.

---

## 3. FLUTTER L10N SETUP

### 3.1 Configuration

```yaml
# pubspec.yaml
dependencies:
  flutter_localizations:
    sdk: flutter
  intl: ^0.19.0

flutter:
  generate: true  # Enable code generation from ARB files
```

```yaml
# l10n.yaml (project root)
arb-dir: lib/l10n
template-arb-file: app_en.arb
output-localization-file: app_localizations.dart
output-class: AppLocalizations
output-dir: lib/l10n/generated
preferred-supported-locales: [en]
nullable-getter: false
untranslated-messages-file: l10n_missing.txt
```

### 3.2 App Configuration

```dart
// lib/app.dart
class PdfProApp extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    
    return MaterialApp.router(
      // Localization
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale, // null = follow system
      
      // Fallback
      localeResolutionCallback: (deviceLocale, supportedLocales) {
        // Try exact match first, then language-only, then English
        for (final supported in supportedLocales) {
          if (supported.languageCode == deviceLocale?.languageCode &&
              supported.countryCode == deviceLocale?.countryCode) {
            return supported;
          }
        }
        for (final supported in supportedLocales) {
          if (supported.languageCode == deviceLocale?.languageCode) {
            return supported;
          }
        }
        return const Locale('en'); // Fallback
      },
      
      routerConfig: _router,
    );
  }
}
```

### 3.3 Locale Provider (User Override)

```dart
@riverpod
class LocaleNotifier extends _$LocaleNotifier {
  @override
  Locale? build() {
    // null = follow system locale
    final stored = ref.read(settingsServiceProvider).getLocaleCode();
    return stored != null ? Locale(stored) : null;
  }

  void setLocale(Locale? locale) {
    state = locale;
    ref.read(settingsServiceProvider).setLocaleCode(locale?.languageCode);
  }
}
```

### 3.4 Directory Structure

```
lib/
└── l10n/
    ├── app_en.arb           # English (source of truth)
    ├── app_hi.arb           # Hindi
    ├── app_es.arb           # Spanish
    ├── app_pt.arb           # Portuguese
    ├── app_ar.arb           # Arabic
    ├── app_fr.arb           # French
    ├── app_de.arb           # German
    └── generated/           # Auto-generated (DO NOT EDIT)
        ├── app_localizations.dart
        ├── app_localizations_en.dart
        ├── app_localizations_hi.dart
        └── ...
```

---

## 4. COMPLETE STRING CATALOG

### 4.1 String Naming Convention

```
[screen]_[element]_[variant]

Examples:
  home_title                → "PDF Pro"
  home_searchHint           → "Search your files..."
  home_recentSection        → "Recent"
  viewer_pageIndicator      → "Page {current} of {total}"
  editor_saveButton         → "Save"
  error_fileNotFound_title  → "File Not Found"
  error_fileNotFound_body   → "This file was moved or deleted"
  dialog_delete_title       → "Delete File?"
  dialog_delete_confirm     → "Delete"
  dialog_delete_cancel      → "Cancel"
  settings_language         → "Language"
  premium_upgradeTitle      → "Go Premium"
```

### 4.2 Complete ARB File (English – Source)

```json
{
  "@@locale": "en",
  "@@last_modified": "2026-03-09",
  
  "__GENERAL__": "=== General / Common ===",
  "appName": "PDF Pro",
  "cancel": "Cancel",
  "confirm": "Confirm",
  "delete": "Delete",
  "done": "Done",
  "edit": "Edit",
  "loading": "Loading...",
  "ok": "OK",
  "retry": "Retry",
  "save": "Save",
  "search": "Search",
  "selectAll": "Select All",
  "share": "Share",
  "undo": "Undo",
  "redo": "Redo",
  "goBack": "Go Back",
  "seeAll": "See all",
  "noResults": "No results found",
  
  "__ONBOARDING__": "=== Onboarding ===",
  "onboarding_welcome_title": "Welcome to PDF Pro",
  "onboarding_welcome_body": "Your complete PDF toolkit – 100% offline, 100% private",
  "onboarding_features_title": "Powerful Tools",
  "onboarding_features_body": "Read, edit, merge, split, compress, scan – all in one app",
  "onboarding_permissions_title": "Quick Setup",
  "onboarding_permissions_body": "We need storage access to manage your PDF files",
  "onboarding_grantPermission": "Grant Access",
  "onboarding_skip": "Skip",
  "onboarding_getStarted": "Get Started",
  
  "__HOME__": "=== Home Screen ===",
  "home_title": "PDF Pro",
  "home_searchHint": "Search your files...",
  "home_quickActions": "Quick Actions",
  "home_recentSection": "Recent",
  "home_emptyRecent_title": "No recent files",
  "home_emptyRecent_body": "Open a PDF or scan a document to get started",
  "home_emptyRecent_cta": "Browse Files",
  
  "__QUICK_TOOLS__": "=== Quick Action Tools ===",
  "tool_scan": "Scan",
  "tool_merge": "Merge",
  "tool_split": "Split",
  "tool_compress": "Compress",
  "tool_imageToPdf": "Image to PDF",
  "tool_lock": "Lock PDF",
  "tool_sign": "Sign",
  "tool_more": "More",
  "tool_rotate": "Rotate",
  "tool_extractPages": "Extract",
  "tool_pdfToImage": "PDF to Image",
  "tool_pdfToText": "PDF to Text",
  "tool_unlock": "Unlock PDF",
  "tool_addWatermark": "Watermark",
  
  "__FILE_BROWSER__": "=== File Browser ===",
  "browser_title": "Files",
  "browser_sortBy": "Sort by",
  "browser_sortName": "Name",
  "browser_sortDate": "Date",
  "browser_sortSize": "Size",
  "browser_viewList": "List view",
  "browser_viewGrid": "Grid view",
  "browser_emptyFolder_title": "No PDFs found",
  "browser_emptyFolder_body": "There are no PDF files in this folder",
  "browser_fileCount": "{count, plural, =0{No files} =1{1 file} other{{count} files}}",
  "@browser_fileCount": {
    "placeholders": { "count": { "type": "int" } }
  },
  "browser_selectedCount": "{count} selected",
  "@browser_selectedCount": {
    "placeholders": { "count": { "type": "int" } }
  },
  
  "__PDF_VIEWER__": "=== PDF Viewer ===",
  "viewer_pageIndicator": "Page {current} of {total}",
  "@viewer_pageIndicator": {
    "placeholders": {
      "current": { "type": "int" },
      "total": { "type": "int" }
    }
  },
  "viewer_thumbnails": "Thumbnails",
  "viewer_bookmarks": "Bookmarks",
  "viewer_search": "Search in PDF",
  "viewer_noBookmarks_title": "No bookmarks yet",
  "viewer_noBookmarks_body": "Tap the bookmark icon while reading",
  "viewer_searchNoResults": "No matches found for \"{query}\"",
  "@viewer_searchNoResults": {
    "placeholders": { "query": { "type": "String" } }
  },
  "viewer_readingMode": "Reading Mode",
  "viewer_dayMode": "Day",
  "viewer_nightMode": "Night",
  "viewer_sepiaMode": "Sepia",
  
  "__PDF_EDITOR__": "=== PDF Editor ===",
  "editor_title": "Edit PDF",
  "editor_highlight": "Highlight",
  "editor_draw": "Draw",
  "editor_text": "Text",
  "editor_image": "Image",
  "editor_signature": "Signature",
  "editor_shape": "Shape",
  "editor_eraser": "Eraser",
  "editor_colorPicker": "Pick Color",
  "editor_thickness": "Thickness",
  "editor_opacity": "Opacity",
  "editor_unsavedTitle": "Unsaved Changes",
  "editor_unsavedBody": "You have unsaved edits. What would you like to do?",
  "editor_unsavedSave": "Save & Close",
  "editor_unsavedDiscard": "Discard",
  "editor_savedSuccess": "Changes saved successfully",
  "editor_signature_draw": "Draw",
  "editor_signature_type": "Type",
  "editor_signature_upload": "Upload",
  
  "__TOOLS_UI__": "=== Tool Screens ===",
  "merge_title": "Merge PDFs",
  "merge_selectFiles": "Select files to merge",
  "merge_addMore": "Add more files",
  "merge_dragToReorder": "Drag to reorder",
  "merge_startMerge": "Merge {count} Files",
  "@merge_startMerge": {
    "placeholders": { "count": { "type": "int" } }
  },
  "merge_progress": "Merging file {current} of {total}...",
  "@merge_progress": {
    "placeholders": {
      "current": { "type": "int" },
      "total": { "type": "int" }
    }
  },
  "merge_success": "Files merged successfully!",
  
  "split_title": "Split PDF",
  "split_selectRange": "Select page range",
  "split_fromPage": "From page",
  "split_toPage": "To page",
  "split_extractAll": "Extract all pages",
  "split_success": "PDF split into {count} files",
  "@split_success": {
    "placeholders": { "count": { "type": "int" } }
  },
  
  "compress_title": "Compress PDF",
  "compress_quality_high": "High Quality",
  "compress_quality_medium": "Balanced",
  "compress_quality_low": "Maximum Compression",
  "compress_original": "Original: {size}",
  "@compress_original": {
    "placeholders": { "size": { "type": "String" } }
  },
  "compress_result": "Compressed: {size} ({percent}% smaller)",
  "@compress_result": {
    "placeholders": {
      "size": { "type": "String" },
      "percent": { "type": "int" }
    }
  },
  
  "__SCANNER__": "=== Scanner ===",
  "scanner_title": "Scan Document",
  "scanner_capture": "Capture",
  "scanner_retake": "Retake",
  "scanner_crop": "Crop",
  "scanner_filter": "Filter",
  "scanner_addPage": "Add Page",
  "scanner_pageCount": "{count, plural, =1{1 page scanned} other{{count} pages scanned}}",
  "@scanner_pageCount": {
    "placeholders": { "count": { "type": "int" } }
  },
  "scanner_saveToPdf": "Save as PDF",
  
  "__SECURITY__": "=== Security / Password ===",
  "security_addPassword": "Add Password",
  "security_removePassword": "Remove Password",
  "security_enterPassword": "Enter password",
  "security_confirmPassword": "Confirm password",
  "security_passwordMismatch": "Passwords do not match",
  "security_passwordSet": "Password protection added",
  "security_passwordRemoved": "Password removed",
  "security_appLock": "App Lock",
  "security_setPin": "Set PIN",
  "security_enterPin": "Enter your PIN",
  "security_pinLength": "PIN must be {min}-{max} digits",
  "@security_pinLength": {
    "placeholders": {
      "min": { "type": "int" },
      "max": { "type": "int" }
    }
  },
  "security_biometricPrompt": "Unlock PDF Pro to access your documents",
  "security_wrongPin": "Incorrect PIN ({remaining} attempts left)",
  "@security_wrongPin": {
    "placeholders": { "remaining": { "type": "int" } }
  },
  "security_locked": "Too many attempts. Try again in {seconds}s",
  "@security_locked": {
    "placeholders": { "seconds": { "type": "int" } }
  },
  
  "__SETTINGS__": "=== Settings ===",
  "settings_title": "Settings",
  "settings_appearance": "Appearance",
  "settings_theme": "Theme",
  "settings_themeLight": "Light",
  "settings_themeDark": "Dark",
  "settings_themeAmoled": "AMOLED Black",
  "settings_themeSystem": "Follow System",
  "settings_language": "Language",
  "settings_languageSystem": "System Default",
  "settings_defaultView": "Default File View",
  "settings_security": "Security",
  "settings_about": "About",
  "settings_version": "Version {version}",
  "@settings_version": {
    "placeholders": { "version": { "type": "String" } }
  },
  "settings_privacyPolicy": "Privacy Policy",
  "settings_rateApp": "Rate this App",
  "settings_clearData": "Clear All Data",
  "settings_clearDataConfirm": "This will delete all bookmarks, settings, and cached data. Your PDF files will not be affected.",
  
  "__PREMIUM__": "=== Premium / Monetization ===",
  "premium_title": "Go Premium",
  "premium_subtitle": "Unlock unlimited access to all tools",
  "premium_feature_noAds": "No advertisements",
  "premium_feature_unlimitedTools": "Unlimited tool usage",
  "premium_feature_batchProcessing": "Batch processing",
  "premium_monthly": "{price}/month",
  "@premium_monthly": {
    "placeholders": { "price": { "type": "String" } }
  },
  "premium_yearly": "{price}/year",
  "@premium_yearly": {
    "placeholders": { "price": { "type": "String" } }
  },
  "premium_restore": "Restore Purchases",
  "premium_dailyLimit": "Daily limit reached ({used}/{max} operations)",
  "@premium_dailyLimit": {
    "placeholders": {
      "used": { "type": "int" },
      "max": { "type": "int" }
    }
  },
  "premium_watchAd": "Watch Ad for +1 Operation",
  
  "__ERRORS__": "=== Error Messages (from error_handling.md) ===",
  "error_fileNotFound": "This file was moved or deleted",
  "error_fileAccessDenied": "Storage permission required",
  "error_storageFull": "Not enough storage. Free up {needed} MB",
  "@error_storageFull": {
    "placeholders": { "needed": { "type": "int" } }
  },
  "error_fileInUse": "File is being used by another app",
  "error_fileTooLarge": "File is too large ({size}). Maximum: {max}",
  "@error_fileTooLarge": {
    "placeholders": {
      "size": { "type": "String" },
      "max": { "type": "String" }
    }
  },
  "error_invalidFileType": "This file type is not supported",
  "error_pdfCorrupted": "This PDF appears to be damaged",
  "error_pdfPasswordRequired": "This PDF is password protected",
  "error_pdfWrongPassword": "Incorrect password ({remaining} attempts left)",
  "@error_pdfWrongPassword": {
    "placeholders": { "remaining": { "type": "int" } }
  },
  "error_operationCancelled": "Operation cancelled",
  "error_operationTimeout": "Operation took too long. Try a smaller file",
  "error_outOfMemory": "Not enough memory. Close other apps and try again",
  "error_unknown": "Something went wrong. Please try again",
  "error_cameraPermission": "Camera permission required for scanning",
  "error_cameraUnavailable": "Camera is not available on this device",
  "error_ocrNoText": "No text found in this image",
  "error_wifiRequired": "Connect to Wi-Fi to use Send to PC",
  "error_purchaseFailed": "Purchase could not be completed. Try again",
  
  "__FILE_METADATA__": "=== File Info ===",
  "file_size_bytes": "{size} B",
  "file_size_kb": "{size} KB",
  "file_size_mb": "{size} MB",
  "file_size_gb": "{size} GB",
  "@file_size_bytes": { "placeholders": { "size": { "type": "String" } } },
  "@file_size_kb": { "placeholders": { "size": { "type": "String" } } },
  "@file_size_mb": { "placeholders": { "size": { "type": "String" } } },
  "@file_size_gb": { "placeholders": { "size": { "type": "String" } } },
  "file_pages": "{count, plural, =1{1 page} other{{count} pages}}",
  "@file_pages": {
    "placeholders": { "count": { "type": "int" } }
  },
  
  "__TIME_RELATIVE__": "=== Relative Time ===",
  "time_justNow": "Just now",
  "time_minutesAgo": "{count, plural, =1{1 minute ago} other{{count} minutes ago}}",
  "@time_minutesAgo": {
    "placeholders": { "count": { "type": "int" } }
  },
  "time_hoursAgo": "{count, plural, =1{1 hour ago} other{{count} hours ago}}",
  "@time_hoursAgo": {
    "placeholders": { "count": { "type": "int" } }
  },
  "time_yesterday": "Yesterday",
  "time_daysAgo": "{count} days ago",
  "@time_daysAgo": {
    "placeholders": { "count": { "type": "int" } }
  },

  "__DIALOGS__": "=== Common Dialogs ===",
  "dialog_delete_title": "Delete File?",
  "dialog_delete_body": "This file will be moved to the recycle bin for 30 days",
  "dialog_deleteForever_title": "Delete Permanently?",
  "dialog_deleteForever_body": "This action cannot be undone",
  "dialog_discard_title": "Discard Changes?",
  "dialog_discard_body": "Your unsaved edits will be lost",
  "dialog_crashRecovery_title": "Recover Unsaved Work?",
  "dialog_crashRecovery_body": "We found unsaved changes from your last session",
  "dialog_crashRecovery_restore": "Restore",
  "dialog_crashRecovery_discard": "Discard",
  
  "__PERMISSIONS__": "=== Permission Rationale ===",
  "permission_storage_title": "Storage Access Needed",
  "permission_storage_body": "PDF Pro needs access to read and manage your PDF files",
  "permission_camera_title": "Camera Access Needed",
  "permission_camera_body": "Required to scan documents with your camera",
  "permission_settings": "Open Settings"
}
```

### 4.3 String Count Summary

| **Category** | **Strings** | **With Placeholders** | **With Plurals** |
|---|---|---|---|
| General/Common | 20 | 0 | 0 |
| Onboarding | 9 | 0 | 0 |
| Home | 7 | 0 | 0 |
| Quick Tools | 14 | 0 | 0 |
| File Browser | 12 | 3 | 1 |
| PDF Viewer | 12 | 2 | 0 |
| PDF Editor | 18 | 0 | 0 |
| Tool Screens | 18 | 6 | 1 |
| Scanner | 7 | 1 | 1 |
| Security | 12 | 3 | 0 |
| Settings | 16 | 1 | 0 |
| Premium | 9 | 4 | 0 |
| Errors | 19 | 5 | 0 |
| File Metadata | 5 | 5 | 1 |
| Relative Time | 5 | 3 | 2 |
| Dialogs | 12 | 0 | 0 |
| Permissions | 5 | 0 | 0 |
| **Total** | **~200** | **~33** | **~6** |

---

## 5. PLURALIZATION & GENDER

### 5.1 ICU Message Syntax (Flutter Standard)

```json
// Plurals: count-dependent messages
"browser_fileCount": "{count, plural, =0{No files} =1{1 file} other{{count} files}}",

// Select: value-dependent messages (e.g., sort order)
"browser_sortedBy": "{field, select, name{Sorted by name} date{Sorted by date} size{Sorted by size} other{Sorted}}",

// Nested: plural inside select
"tool_processedFiles": "{count, plural, =1{Processed 1 file successfully} other{Processed {count} files successfully}}"
```

### 5.2 Languages with Complex Plurals

| **Language** | **Plural Forms** | **Example** |
|---|---|---|
| English | one, other | 1 file / 5 files |
| Hindi | one, other | 1 फ़ाइल / 5 फ़ाइलें |
| Arabic | zero, one, two, few, many, other | 0 ملفات / 1 ملف / 2 ملفان / 3 ملفات / 11 ملفاً / 100 ملف |
| Russian | one, few, many, other | 1 файл / 2 файла / 5 файлов / 21 файл |
| French | one, other | 1 fichier / 5 fichiers |

> [!IMPORTANT]
> **Arabic has 6 plural forms.** Every pluralized string MUST define all 6 forms in `app_ar.arb`, or the `intl` package will throw a runtime error. Flutter's ICU handles this – just provide the translations.

---

## 6. DATE, TIME & NUMBER FORMATTING

### 6.1 Locale-Aware Formatting

```dart
import 'package:intl/intl.dart';

class LocaleFormatters {
  /// File size: "2.3 MB" (English) / "2,3 MB" (German)
  static String formatFileSize(int bytes, AppLocalizations l10n) {
    if (bytes < 1024) return l10n.file_size_bytes(bytes.toString());
    if (bytes < 1024 * 1024) {
      return l10n.file_size_kb((bytes / 1024).toStringAsFixed(1));
    }
    if (bytes < 1024 * 1024 * 1024) {
      return l10n.file_size_mb((bytes / (1024 * 1024)).toStringAsFixed(1));
    }
    return l10n.file_size_gb((bytes / (1024 * 1024 * 1024)).toStringAsFixed(1));
  }

  /// Date: "Mar 9, 2026" (en) / "9 मार्च 2026" (hi) / "٩ مارس ٢٠٢٦" (ar)
  static String formatDate(DateTime date, String localeCode) {
    return DateFormat.yMMMd(localeCode).format(date);
  }

  /// Time: "3:05 PM" (en) / "15:05" (de) / "٣:٠٥ م" (ar)
  static String formatTime(DateTime time, String localeCode) {
    return DateFormat.jm(localeCode).format(time);
  }

  /// Relative time: "5 min ago", "Yesterday"
  static String formatRelative(DateTime dateTime, AppLocalizations l10n) {
    final now = DateTime.now();
    final diff = now.difference(dateTime);

    if (diff.inMinutes < 1) return l10n.time_justNow;
    if (diff.inMinutes < 60) return l10n.time_minutesAgo(diff.inMinutes);
    if (diff.inHours < 24) return l10n.time_hoursAgo(diff.inHours);
    if (diff.inDays == 1) return l10n.time_yesterday;
    if (diff.inDays < 30) return l10n.time_daysAgo(diff.inDays);
    return formatDate(dateTime, Intl.getCurrentLocale());
  }

  /// Number: "1,234" (en) / "1.234" (de) / "١٬٢٣٤" (ar)
  static String formatNumber(int number, String localeCode) {
    return NumberFormat('#,##0', localeCode).format(number);
  }

  /// Currency: "₹299" (hi) / "$3.99" (en) / "3,99 €" (de)
  static String formatCurrency(double amount, String currencyCode, String localeCode) {
    return NumberFormat.simpleCurrency(name: currencyCode, locale: localeCode)
        .format(amount);
  }
}
```

---

## 7. RTL (RIGHT-TO-LEFT) SUPPORT

### 7.1 RTL Languages: Arabic (`ar`)

| **Element** | **LTR** | **RTL** | **Flutter Handling** |
|---|---|---|---|
| Text alignment | Left | Right | Automatic with `Directionality` |
| Navigation rail/drawer | Left side | Right side | `Scaffold` auto-mirrors |
| Back button | Left (←) | Right (→) | `AppBar` auto-mirrors |
| List item icons | Left | Right | Use `leading`/`trailing` not `Row` |
| Progress direction | Left→Right | Right→Left | Use `Directionality` widget |
| Page turn gesture | Swipe left→next | Swipe right→next | Needs manual handling |

### 7.2 RTL Implementation Rules

```dart
// ✅ GOOD: Use EdgeInsetsDirectional (auto-mirrors)
padding: const EdgeInsetsDirectional.only(start: 16, end: 8),

// ❌ BAD: Fixed left/right (breaks RTL)
padding: const EdgeInsets.only(left: 16, right: 8),

// ✅ GOOD: Use AlignmentDirectional
alignment: AlignmentDirectional.centerStart,

// ❌ BAD: Fixed alignment
alignment: Alignment.centerLeft,

// ✅ GOOD: Use TextDirection-aware icons
Icon(Directionality.of(context) == TextDirection.rtl
    ? Icons.arrow_forward
    : Icons.arrow_back),

// ✅ GOOD: Use Directionality for custom painters
@override
void paint(Canvas canvas, Size size) {
  final isRtl = textDirection == TextDirection.rtl;
  final startX = isRtl ? size.width : 0;
}
```

### 7.3 RTL Testing Checklist

| **Screen** | **Check** | **Status** |
|---|---|---|
| Home | Search bar, quick actions grid, recent list | P2 |
| File Browser | File tiles, sort controls, selection | P2 |
| PDF Viewer | Page indicator, toolbar order | P2 |
| Editor | Tool palette order, color picker | P2 |
| Settings | List tiles, switches on correct side | P2 |
| Dialogs | Button order (action on start side) | P2 |

---

## 8. DYNAMIC CONTENT & ERROR MESSAGES

### 8.1 Error Message Localization

```dart
// Every AppFailure uses localized messages via AppLocalizations
sealed class AppFailure implements Exception {
  String getMessage(AppLocalizations l10n);
}

class FileNotFoundFailure extends AppFailure {
  @override
  String getMessage(AppLocalizations l10n) => l10n.error_fileNotFound;
}

class StorageFullFailure extends AppFailure {
  final int neededMB;
  const StorageFullFailure({this.neededMB = 0});

  @override
  String getMessage(AppLocalizations l10n) => l10n.error_storageFull(neededMB);
}

class PdfWrongPasswordFailure extends AppFailure {
  final int remaining;
  const PdfWrongPasswordFailure({this.remaining = 0});

  @override
  String getMessage(AppLocalizations l10n) => l10n.error_pdfWrongPassword(remaining);
}
```

### 8.2 Usage in Widgets

```dart
// Always get l10n from context, never hardcode
Widget build(BuildContext context) {
  final l10n = AppLocalizations.of(context);

  return Text(l10n.home_title);           // "PDF Pro"
  return Text(l10n.viewer_pageIndicator(  // "Page 5 of 20"
    current: 5, total: 20,
  ));
  return Text(l10n.browser_fileCount(42)); // "42 files"
}
```

---

## 9. APP STORE LISTING LOCALIZATION

### 9.1 Play Store Metadata per Language

| **Field** | **Max Length** | **Translate?** | **Example (en)** |
|---|---|---|---|
| App Name | 30 chars | ✅ Yes | "PDF Pro – Editor & Scanner" |
| Short Description | 80 chars | ✅ Yes | "Read, edit, merge, split PDFs. 100% offline & private." |
| Full Description | 4000 chars | ✅ Yes | Feature list, benefits, privacy statement |
| Screenshots | 8 images | ✅ Yes (text overlay) | Feature screenshots with localized captions |
| Feature Graphic | 1 image | ✅ Yes (if text overlay) | Banner image |
| Release Notes | 500 chars | ✅ Yes | "Bug fixes and performance improvements" |

### 9.2 Play Store Description Structure (Translatable)

```
📄 PDF Pro – Your Complete PDF Toolkit

✅ 100% Offline – No internet required
🔒 100% Private – Your documents never leave your device

📖 READ
• Fast PDF viewer with night mode
• Bookmarks, search, and text selection

✏️ EDIT
• Highlight, draw, and add text
• Insert images and signatures

🛠️ TOOLS
• Merge multiple PDFs into one
• Split PDF into separate pages
• Compress PDF to reduce file size
• Convert images to PDF

📷 SCAN
• Scan documents with your camera
• Auto-crop and enhance

🔐 SECURITY
• Add/remove PDF passwords
• App lock with PIN and fingerprint

💡 PREMIUM (optional)
• Remove ads
• Unlimited tool usage
• Batch processing

No account needed. No data collection. Just PDFs.
```

---

## 10. TRANSLATION WORKFLOW & QUALITY

### 10.1 Translation Process

| **Step** | **Who** | **Tool** | **Output** |
|---|---|---|---|
| 1. Write English strings | Developer | VS Code | `app_en.arb` |
| 2. Generate keys list | CI/build_runner | `flutter gen-l10n` | `l10n_missing.txt` |
| 3. Translate | Community / AI-assisted | Crowdin / Manual | `app_xx.arb` |
| 4. Review translation | Native speaker reviewer | GitHub PR review | Approved `app_xx.arb` |
| 5. Integration test | CI | `flutter test` | No missing keys |

### 10.2 Quality Gates for Translations

| **Gate** | **Check** | **Automated?** |
|---|---|---|
| All keys present | Every key in `app_en.arb` exists in target ARB | ✅ `l10n_missing.txt` |
| Placeholders preserved | `{count}`, `{size}` present in translations | ✅ ARB format validation |
| No untranslated English | Target ARB strings differ from English | ⚠️ Semi-automated diff |
| String length | Translation not >2× English length | ⚠️ Script check |
| No profanity | Basic profanity filter | ⚠️ Semi-automated |
| Plurals complete | All forms for language's plural rules | ✅ `intl` package runtime check |

---

## 11. TESTING LOCALIZATION

### 11.1 Test Matrix

| **Test** | **Priority** | **Method** | **Count** |
|---|---|---|---|
| All widgets use `l10n`, no hardcoded strings | 🔴 P0 | Grep for raw strings + lint rule | 1 (CI lint) |
| Missing keys generate `l10n_missing.txt` | 🔴 P0 | `flutter gen-l10n` | Automated |
| Plurals render correctly (0, 1, many) | 🟡 P1 | Unit test per plural string | 6 |
| Date/time formatting per locale | 🟡 P1 | Unit test | 5 |
| RTL layout doesn't break | 🟡 P2 | Widget test with `Directionality.rtl` | 4 |
| Overflow on 2× length strings | 🟡 P2 | Widget test with German locale | 3 |
| Locale switch applies immediately | 🟡 P1 | Widget test | 2 |

### 11.2 Example: Pseudolocale Test (Overflow Detection)

```dart
// Test that UI handles long strings (German is ~30% longer than English)
testWidgets('Home screen handles long tool labels without overflow', (tester) async {
  await tester.pumpApp(
    const HomeScreen(),
    overrides: [
      localeProvider.overrideWithValue(const Locale('de')),
    ],
  );

  // Verify no overflow errors
  expect(tester.takeException(), isNull);

  // Verify all tool labels are visible (may be truncated with ellipsis)
  expect(find.byType(ToolCard), findsWidgets);
});
```

---

## 12. ACCESSIBILITY & LOCALE INTERACTION

### 12.1 Semantic Labels Must Be Localized

```dart
// ✅ GOOD: Localized semantic label
Semantics(
  label: l10n.tool_merge,
  child: ToolCard(icon: Icons.merge, label: l10n.tool_merge),
)

// ❌ BAD: Hardcoded English
Semantics(
  label: 'Merge PDFs',
  child: ToolCard(icon: Icons.merge, label: 'Merge'),
)
```

### 12.2 TTS (Text-to-Speech) Locale Matching

```dart
// When using TTS for PDF reading, match document language
class TtsService {
  Future<void> setLanguageForDocument(String detectedLang) async {
    final tts = FlutterTts();
    final available = await tts.getLanguages;
    
    // Try exact locale, then language-only fallback
    if (available.contains(detectedLang)) {
      await tts.setLanguage(detectedLang);
    } else {
      await tts.setLanguage('en-US'); // Fallback
    }
  }
}
```

---

## 13. IMPLEMENTATION ROADMAP

| **Phase** | **Timeline** | **Languages** | **Strings** | **Tasks** |
|---|---|---|---|---|
| MVP | Sprint 1-7 | English only | 200 | Write all ARBs, set up `l10n.yaml`, implement formatters |
| Post-Launch M1 | Day 121-150 | + Hindi | 200 | Translate, test Devanagari rendering |
| Post-Launch M2 | Day 151-180 | + Spanish, Portuguese | 200 each | Community translations via GitHub |
| Post-Launch M3 | Day 181-210 | + Arabic, French, German | 200 each | RTL support, overflow testing |
| Growth | Day 211+ | + 6 more languages | 200 each | Crowdin integration, automated workflow |

---

## 14. LOCALIZATION WORKFLOW DIAGRAMS

### 14.1 Translation Pipeline

```mermaid
graph TD
    DEV["Developer writes<br/>app_en.arb"] --> GEN["flutter gen-l10n"]
    GEN --> MISSING["l10n_missing.txt<br/>(lists untranslated keys)"]
    GEN --> DART["Generated Dart<br/>AppLocalizations class"]

    MISSING --> TRANSLATE["Translator creates<br/>app_xx.arb"]
    TRANSLATE --> PR["GitHub Pull Request"]
    PR --> REVIEW["Native speaker<br/>reviews translations"]
    REVIEW -->|Approved| MERGE["Merge to develop"]
    REVIEW -->|Changes needed| TRANSLATE

    MERGE --> CI["CI: flutter gen-l10n<br/>+ flutter test"]
    CI --> RELEASE["Include in<br/>next release"]

    style DEV fill:#E3F2FD,stroke:#1565C0
    style RELEASE fill:#C8E6C9,stroke:#2E7D32
```

### 14.2 Locale Resolution Flow

```mermaid
graph TD
    LAUNCH["App Launch"] --> USER_PREF{"User set<br/>language<br/>in Settings?"}
    
    USER_PREF -->|Yes| USE_PREF["Use stored<br/>locale preference"]
    USER_PREF -->|No| DEVICE["Read device<br/>locale"]

    DEVICE --> EXACT{"Exact match<br/>in supported?"}
    EXACT -->|"es_MX in supported"| USE_EXACT["Use es_MX"]
    EXACT -->|No| LANG{"Language match<br/>in supported?"}
    LANG -->|"es in supported"| USE_LANG["Use es"]
    LANG -->|No| FALLBACK["Use English (en)"]

    USE_PREF & USE_EXACT & USE_LANG & FALLBACK --> APPLY["Apply locale<br/>to MaterialApp"]
    APPLY --> RENDER["Render app with<br/>localized strings"]

    style FALLBACK fill:#FFF9C4,stroke:#F57F17
    style RENDER fill:#C8E6C9,stroke:#2E7D32
```

### 14.3 RTL Adaptation Decision

```mermaid
graph TD
    LOCALE["Current Locale"] --> CHECK{"Language<br/>code?"}
    
    CHECK -->|"ar, he, fa, ur"| RTL["Set TextDirection.rtl"]
    CHECK -->|All others| LTR["Set TextDirection.ltr"]

    RTL --> MIRROR["Mirror layout:<br/>• Nav on right<br/>• Back arrow →<br/>• Text right-aligned<br/>• Padding flipped"]
    LTR --> NORMAL["Standard layout"]

    RTL --> FONT{"Need RTL font?"}
    FONT -->|"ar"| NOTO_AR["Load Noto Sans Arabic"]
    FONT -->|"he"| NOTO_HE["Load Noto Sans Hebrew"]

    style RTL fill:#E3F2FD,stroke:#1565C0
    style LTR fill:#C8E6C9,stroke:#2E7D32
```

### 14.4 Language Rollout Timeline

```mermaid
gantt
    title Language Rollout Plan
    dateFormat YYYY-MM-DD
    axisFormat %b %Y

    section MVP
    English (source)           :en, 2026-03-10, 120d

    section Phase 1 (India)
    Hindi                      :hi, 2026-07-08, 30d

    section Phase 2 (Americas)
    Spanish                    :es, 2026-08-07, 30d
    Portuguese                 :pt, 2026-08-07, 30d

    section Phase 3 (MENA + EU)
    Arabic (+ RTL support)     :ar, 2026-09-06, 30d
    French                     :fr, 2026-09-06, 30d
    German                     :de, 2026-09-06, 30d

    section Phase 4 (Asia + Growth)
    Indonesian + Turkish       :id, 2026-10-06, 30d
    Japanese + Korean          :ja, 2026-11-05, 30d
    Chinese + Russian          :zh, 2026-12-05, 30d
```
