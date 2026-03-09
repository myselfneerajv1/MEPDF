# 🏗️ PDF PRO Editor – Enhanced TAD v7.1.0
## Part 3: Security, Performance, Error Handling, Testing & CI/CD

---

## 9. SECURITY ARCHITECTURE – Enhanced

### 9.1 Corrections

| **Original** | **Issue** | **Enhanced** |
|---|---|---|
| AES-256 via `encrypt` package | ✅ Correct algorithm, but `encrypt` uses ECB mode by default | Use **AES-256-GCM** explicitly (authenticated encryption) |
| PIN stored as SHA-256 hash | ⚠️ SHA-256 alone is fast = brute-forceable | Use **PBKDF2** with 100K iterations + random salt |
| Biometric fallback to PIN | ✅ Good | Add **rate limiting**: 5 failed PINs → 30s lockout → doubles each time |
| Redaction removes from content stream | ✅ Good approach | Add **verification**: after redaction, attempt text extraction on area to confirm removal |
| Secure delete overwrites with zeros | ⚠️ Single-pass may not be sufficient on flash storage | On flash/eMMC, single-pass is actually sufficient (wear leveling makes multi-pass pointless). Add file **rename to random name before delete** to prevent filename leakage |

### 9.2 🆕 Threat Model (Missing from Original)

| **Threat** | **Attack Vector** | **Mitigation** |
|---|---|---|
| Unauthorized app access | Physical device access | App Lock (PIN + biometric) |
| Data extraction from device | ADB backup, rooted device | **`android:allowBackup="false"`** + encrypted database |
| Screenshot of sensitive docs | Screen recording apps | **`FLAG_SECURE`** on viewer/editor screens (optional user toggle) |
| Clipboard sniffing | Malicious apps reading clipboard | Clear clipboard after 60s when copying from protected PDF |
| Debug/reverse engineering | APK decompilation | ProGuard/R8 obfuscation + **root detection** (optional) |
| Temp file exposure | Files left in cache directory | **Cleanup on every app launch** + cleanup on `AppLifecycleState.detached` |

### 9.3 🆕 Encryption Key Management

```mermaid
graph TD
    FIRST["First App Launch"] --> GEN["Generate 256-bit<br/>random key"]
    GEN --> STORE["Store in<br/>flutter_secure_storage<br/>(Android Keystore backed)"]
    STORE --> ENCRYPT["Use key for<br/>SQLCipher DB encryption"]

    NEXT["Subsequent Launches"] --> READ["Read key from<br/>flutter_secure_storage"]
    READ --> DECRYPT["Open encrypted DB"]

    BIOMETRIC["Biometric Auth"] --> VERIFY["local_auth verifies<br/>fingerprint/face"]
    VERIFY -->|Success| UNLOCK["Unlock app"]
    VERIFY -->|Fail| PIN["Fallback to PIN"]
    PIN --> HASH["Verify PBKDF2<br/>hash match"]
    HASH -->|Match| UNLOCK
    HASH -->|Fail x5| LOCKOUT["Progressive lockout<br/>30s → 60s → 120s → 300s"]
```

---

## 10. ERROR HANDLING – Enhanced

### 10.1 Corrections to Result Pattern

| **Original** | **Issue** | **Enhancement** |
|---|---|---|
| `Result<T>` sealed class | ✅ Good pattern | Add **`mapSuccess`** and **`mapFailure`** extension methods for chaining |
| `AppFailure` hierarchy | ✅ Good hierarchy | Add **`recoverable`** flag to each failure type |
| `ErrorHandler.getMessage` | Static function | Make it **localizable** via `AppLocalizations` integration |

### 10.2 🆕 Enhanced AppFailure (Categorized)

```dart
sealed class AppFailure {
  const AppFailure();
  
  String get code; // For analytics logging
  bool get isRecoverable; // Can the user retry?
  
  // User-facing message via localization
  String getMessage(AppLocalizations l10n);
}

// File Operations
final class FileNotFoundFailure extends AppFailure { ... }
final class FileCorruptedFailure extends AppFailure { ... }
final class StorageFullFailure extends AppFailure { ... }
final class FileInUseFailure extends AppFailure { ... }

// PDF Operations
final class PdfPasswordRequiredFailure extends AppFailure { ... }
final class PdfWrongPasswordFailure extends AppFailure { ... }
final class PdfCorruptedFailure extends AppFailure { ... }
final class PdfTooLargeFailure extends AppFailure { ... }

// Permission
final class PermissionDeniedFailure extends AppFailure { ... }
final class PermissionPermanentlyDeniedFailure extends AppFailure { ... }

// Security
final class AuthenticationFailedFailure extends AppFailure { ... }
final class AppLockedFailure extends AppFailure { ... }

// Operations
final class OperationCancelledFailure extends AppFailure { ... }
final class OperationTimeoutFailure extends AppFailure { ... }
final class InsufficientMemoryFailure extends AppFailure { ... }

// Premium
final class FreeTierLimitReachedFailure extends AppFailure { ... }
final class PurchaseFailedFailure extends AppFailure { ... }
```

### 10.3 🆕 Error Recovery Matrix (Missing from Original)

| **Error** | **User Sees** | **Recovery Action** | **Auto-Recovery?** |
|---|---|---|---|
| File not found | "File was moved or deleted" | Remove from recent, offer deletion | ✅ Auto-remove |
| PDF corrupted | "This file appears damaged" | Suggest re-download | ❌ Manual |
| Storage full | "Not enough storage (need XMB)" | Link to storage manager | ❌ Manual |
| Wrong password | "Incorrect password (X attempts left)" | Retry input | ✅ Auto-retry |
| Permission denied | "Storage access needed" | Open settings button | ❌ Manual |
| Operation timeout | "Taking too long. Try with a smaller file" | Cancel + retry option | ✅ Auto-cancel |
| Free tier limit | "Daily limit reached" | Show paywall | ❌ Manual (upgrade) |
| Crash recovery | "We recovered your unsaved work" | Restore from auto-save | ✅ Auto-restore |

---

## 11. PERFORMANCE OPTIMIZATION – Enhanced

### 11.1 Corrections

| **Original** | **Issue** | **Enhancement** |
|---|---|---|
| LRU cache 30MB | Fixed for all devices | **Adaptive**: 15MB (≤3GB RAM), 30MB (4-6GB), 50MB (≥8GB) |
| Images downscaled to 1024px | Too aggressive for print-quality PDFs | **2048px for display, original for export** |
| `const` widgets emphasis | ✅ Good | Also add **`RepaintBoundary`** around drawing canvas and thumbnail grid |
| ShaderWarmUp pre-compile | Flutter 3.24+ Impeller doesn't need shader warmup | **Remove ShaderWarmUp** – Impeller compiles shaders at build time, not runtime |
| "Only renders current page ±2" | Not specified how | Use **`Syncfusion`'s built-in lazy loading** – it handles page windowing internally |

### 11.2 🆕 Startup Optimization Timeline

```mermaid
gantt
    title App Startup Timeline (Target: < 3s)
    dateFormat X
    axisFormat %Ls

    section Critical Path
    Native splash display     :s1, 0, 200
    Flutter engine init       :s2, 200, 800
    Database open (Drift)     :s3, 800, 300
    Settings load (Hive)      :s4, 800, 200
    Theme application         :s5, after s4, 100
    First frame render        :milestone, after s5, 0

    section Deferred (Post First Frame)
    Ad SDK init               :d1, after s5, 500
    Analytics init            :d2, after s5, 200
    Feature flags load        :d3, after s5, 100
    File indexing              :d4, after d1, 1000

    section On-Demand
    Camera init               :o1, 3000, 500
    OCR model load            :o2, 3000, 2000
```

### 11.3 🆕 Memory Budget per Screen

| **Screen** | **Base** | **Peak** | **Strategy** |
|---|---|---|---|
| Home | 40MB | 60MB | Lazy-load thumbnails |
| File Browser | 50MB | 80MB | Virtual list, offscreen disposal |
| PDF Viewer | 80MB | 180MB | Page windowing (current ±1) |
| PDF Editor | 100MB | 220MB | Annotation layer streaming |
| Scanner | 60MB | 150MB | Release camera on background |
| Merge Tool | 50MB | 200MB | Isolate-based, stream results |

### 11.4 🆕 Performance Monitoring Hooks

```dart
// Add to every provider for performance tracking
class PerformanceTracker {
  static void trackOperation(String name, Future Function() operation) async {
    final stopwatch = Stopwatch()..start();
    try {
      await operation();
    } finally {
      stopwatch.stop();
      AppLogger.performance('$name completed in ${stopwatch.elapsedMilliseconds}ms');
      if (stopwatch.elapsedMilliseconds > 5000) {
        AppLogger.warning('$name exceeded 5s threshold!');
      }
    }
  }
}
```

---

## 12. TESTING STRATEGY – Enhanced

### 12.1 Corrections

| **Original** | **Issue** | **Enhancement** |
|---|---|---|
| 200 unit tests | Aspirational for solo dev in 75 days | **Start with 50 critical-path tests**, expand to 200 post-launch |
| `bloc_test` package included | Not using BLoC | **Remove.** Use Riverpod testing with `ProviderContainer` |
| Widget tests "golden tests" | Golden tests are fragile across platforms | Use **interaction tests** primarily, golden tests only for design system components |
| 80% coverage in CI | Unrealistic for MVP timeline | **60% for MVP**, 80% for v1.1 |

### 12.2 🆕 Testing Priority (What to Test First)

| **Priority** | **What** | **Tests** | **Why** |
|---|---|---|---|
| 🔴 P0 | Result/AppFailure pattern | 10 | Foundation of all error handling |
| 🔴 P0 | File operations (CRUD) | 15 | Core data integrity |
| 🔴 P0 | PDF open/save flow | 10 | Primary user flow |
| 🟡 P1 | Merge/Split/Compress | 10 | Key tool operations |
| 🟡 P1 | Premium limits | 5 | Revenue protection |
| 🟡 P1 | Encryption/Decryption | 5 | Security-critical |
| **Total MVP** | | **55 tests** | |

### 12.3 🆕 Test File Organization

```
test/
├── core/
│   ├── errors/
│   │   ├── result_test.dart
│   │   └── app_failure_test.dart
│   ├── utils/
│   │   ├── file_utils_test.dart
│   │   └── encryption_utils_test.dart
│   └── extensions/
│       └── string_extensions_test.dart
├── features/
│   ├── file_browser/
│   │   ├── data/file_repository_impl_test.dart
│   │   ├── domain/search_files_usecase_test.dart
│   │   └── presentation/file_browser_provider_test.dart
│   ├── pdf_viewer/
│   │   ├── domain/open_pdf_usecase_test.dart
│   │   └── presentation/pdf_document_provider_test.dart
│   └── tools/
│       ├── merge/merge_provider_test.dart
│       └── compress/compress_provider_test.dart
├── services/
│   ├── security_service_test.dart
│   └── iap_service_test.dart
├── integration/
│   ├── open_and_read_pdf_test.dart
│   ├── edit_and_save_test.dart
│   └── merge_split_test.dart
└── helpers/
    ├── mock_factories.dart
    ├── test_data.dart
    └── fake_database.dart
```

---

## 13. CI/CD – Enhanced

### 13.1 Corrections

| **Original** | **Issue** | **Enhancement** |
|---|---|---|
| GitHub Actions + Fastlane | ✅ Good combo | Add **Codemagic** as alternative (better Flutter support, free tier) |
| Coverage ≥ 80% gate | Too high for MVP | **60% for first 3 months**, then increase 5%/month |
| Keystore in base64 secret | ✅ Correct | Also add **key rotation plan** (yearly) |
| No artifact storage | Build outputs not persisted | Add **GitHub Releases** for tagged builds |

### 13.2 🆕 CI Pipeline (Corrected)

```yaml
# .github/workflows/ci.yml
name: CI
on: [push, pull_request]

jobs:
  analyze:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with: { flutter-version: '3.24.0' }
      - run: flutter pub get
      - run: dart analyze --fatal-infos  # Strict analysis
      - run: dart format --set-exit-if-changed .

  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
      - run: flutter pub get
      - run: flutter test --coverage
      - name: Check coverage
        run: |
          COVERAGE=$(lcov --summary coverage/lcov.info | grep "lines" | awk '{print $2}' | tr -d '%')
          if (( $(echo "$COVERAGE < 60" | bc -l) )); then
            echo "Coverage $COVERAGE% is below 60% threshold"
            exit 1
          fi

  build:
    runs-on: ubuntu-latest
    needs: [analyze, test]
    if: github.ref == 'refs/heads/main'
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
      - run: flutter build apk --release --dart-define=ENV=release
      - uses: actions/upload-artifact@v4
        with:
          name: release-apk
          path: build/app/outputs/flutter-apk/app-release.apk
```

### 13.3 🆕 Build Flavors (Corrected)

| **Flavor** | **Dart Define** | **Ads** | **Logging** | **DB** |
|---|---|---|---|---|
| `debug` | `ENV=debug` | Test ads (always show) | Verbose | Unencrypted |
| `staging` | `ENV=staging` | Test ads | Info level | Encrypted |
| `release` | `ENV=release` | Production ads | Error only | Encrypted |

---

## 14. BUILD CONFIGURATION – Enhanced

### 14.1 Corrections

| **Original** | **Issue** | **Enhancement** |
|---|---|---|
| `compileSdk = 35` | ✅ Correct | Keep current |
| `minSdk = 26` | Too old – Android 8 | **`minSdk = 28`** (Android 9) |
| ProGuard rules minimal | Missing many keep rules | Enhanced rules below |

### 14.2 🆕 Enhanced ProGuard Rules

```
# Flutter
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Drift / SQLite
-keep class drift.** { *; }

# Syncfusion
-keep class com.syncfusion.** { *; }
-dontwarn com.syncfusion.**

# ML Kit
-keep class com.google.mlkit.** { *; }
-dontwarn com.google.mlkit.**

# Google Ads
-keep class com.google.android.gms.ads.** { *; }

# Billing
-keep class com.android.vending.billing.** { *; }

# Keep annotations
-keepattributes *Annotation*

# Encryption
-keep class javax.crypto.** { *; }
-keep class java.security.** { *; }
```

### 14.3 🆕 AndroidManifest Permissions (Missing from TAD)

```xml
<!-- Required -->
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"
    android:maxSdkVersion="32" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE"
    android:maxSdkVersion="29" />
<uses-permission android:name="android.permission.READ_MEDIA_IMAGES" />  <!-- API 33+ -->
<uses-permission android:name="android.permission.CAMERA" />

<!-- For Send to PC -->
<uses-permission android:name="android.permission.ACCESS_WIFI_STATE" />
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
<uses-permission android:name="android.permission.INTERNET" />

<!-- Optional -->
<uses-permission android:name="android.permission.USE_BIOMETRIC" />
<uses-permission android:name="android.permission.VIBRATE" />

<!-- Security -->
<application android:allowBackup="false"
             android:networkSecurityConfig="@xml/network_security_config">
```

### 14.4 🆕 Network Security Config (Required for Send to PC)

```xml
<!-- android/app/src/main/res/xml/network_security_config.xml -->
<network-security-config>
    <domain-config cleartextTrafficPermitted="true">
        <domain includeSubdomains="true">localhost</domain>
        <domain includeSubdomains="true">192.168.0.0/16</domain>
        <domain includeSubdomains="true">10.0.0.0/8</domain>
    </domain-config>
</network-security-config>
```
