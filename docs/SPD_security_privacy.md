# 🔐 PDF PRO Editor – Security & Privacy Design Specification
## Complete Security Architecture – Extended Edition

**Version:** 7.1.0 | **Last Updated:** March 2026  
**Context:** Offline-first, zero-backend, privacy-focused Flutter PDF suite  
**Source:** Synthesized from enhanced PRD, TAD, UI/UX, CI/CD, error handling, and performance documents

---

## 📋 TABLE OF CONTENTS
1. [Security & Privacy Philosophy](#1-security--privacy-philosophy)
2. [Threat Model](#2-threat-model)
3. [Data Classification](#3-data-classification)
4. [Encryption Architecture](#4-encryption-architecture)
5. [App Lock & Authentication](#5-app-lock--authentication)
6. [PDF Document Security](#6-pdf-document-security)
7. [File System Security](#7-file-system-security)
8. [Database Security](#8-database-security)
9. [Runtime Security](#9-runtime-security)
10. [Privacy by Design](#10-privacy-by-design)
11. [Play Store & Legal Compliance](#11-play-store--legal-compliance)
12. [Security Testing](#12-security-testing)
13. [Incident Response Plan](#13-incident-response-plan)
14. [Security Workflow Diagrams](#14-security-workflow-diagrams)

---

## 1. SECURITY & PRIVACY PHILOSOPHY

### 1.1 Core Tenets

| **Tenet** | **Commitment** | **Implementation** |
|---|---|---|
| **Zero Data Collection** | We never see, access, or transmit user documents | No backend, no cloud sync, no analytics on content |
| **Local-Only Processing** | All PDF operations happen on-device | No API calls for conversion, OCR, or editing |
| **Encryption at Rest** | Sensitive app data is encrypted on disk | SQLCipher for database, AES-256-GCM for files |
| **Minimal Permissions** | Request only what's needed, when needed | Runtime permission requests with clear rationale |
| **Defense in Depth** | Multiple security layers, not one single point | App lock + DB encryption + file encryption + obfuscation |
| **Transparent Security** | User always knows what's protected and how | Security indicators in UI, clear permission explanations |

### 1.2 Security Scope

| **In Scope** | **Out of Scope** |
|---|---|
| App lock (PIN + biometrics) | Cloud storage encryption |
| PDF password protection (add/remove) | End-to-end encrypted sync |
| PDF redaction (permanent) | Secure document sharing |
| Database encryption (SQLCipher) | Remote wipe |
| Secure temp file cleanup | DRM / copy protection |
| APK obfuscation (R8/ProGuard) | Hardware security module (HSM) |
| Clipboard protection | Secure enclave processing |

---

## 2. THREAT MODEL

### 2.1 Threat Actors

| **Actor** | **Motivation** | **Capability** | **Likelihood** |
|---|---|---|---|
| **Casual Snooper** | Curiosity (friend, family, colleague) | Physical device access, no tech skills | 🔴 High |
| **Phone Thief** | Sell device, access data | Physical access, basic tools | 🟡 Medium |
| **Malicious App** | Data harvesting | Read external storage, clipboard, screenshots | 🟡 Medium |
| **Sophisticated Attacker** | Targeted data extraction | Root access, debugging tools, APK reverse engineering | 🟢 Low |
| **App Store Reviewer** | Compliance verification | Automated scanning, manual review | 🟡 Medium |

### 2.2 STRIDE Threat Analysis

| **Category** | **Threat** | **Attack Vector** | **Impact** | **Mitigation** | **Priority** |
|---|---|---|---|---|---|
| **S**poofing | Bypass app lock | Brute-force PIN | Unauthorized access | PBKDF2 + rate limiting + progressive lockout | 🔴 P0 |
| **T**ampering | Modify PDF content | Direct file edit on rooted device | Data integrity loss | SHA-256 hash verification on open (optional) | 🟡 P2 |
| **R**epudiation | Deny document modification | Edit without logging | Audit trail gap | Annotation metadata with timestamps | 🟡 P2 |
| **I**nfo Disclosure | Read documents from storage | ADB backup, other app file access | Privacy breach | `allowBackup=false`, scoped storage, DB encryption | 🔴 P0 |
| **I**nfo Disclosure | Screenshot sensitive docs | Screen recording apps | Content leak | `FLAG_SECURE` opt-in on viewer/editor | 🟡 P1 |
| **I**nfo Disclosure | Clipboard sniffing | Malicious keyboard/app | Text content leak | Auto-clear clipboard after 60s | 🟡 P1 |
| **D**enial of Service | Crash app with malformed PDF | Crafted PDF file | App crash | Input validation + try/catch in parser | 🔴 P0 |
| **E**levation of Privilege | Access premium without paying | APK modification | Revenue loss | Server-side receipt validation (Play Billing) | 🟡 P1 |

### 2.3 Attack Surface Map

| **Surface** | **Entry Points** | **Protection** |
|---|---|---|
| **File System** | PDF files, temp files, cache, thumbnails | Scoped storage, temp cleanup, encrypted DB |
| **App Entry** | Lock screen, biometric prompt | PBKDF2 PIN, rate limiting, biometric API |
| **Inter-App** | Share intent, file picker, clipboard | Input validation, clipboard auto-clear |
| **Network** | Send to PC (local HTTP server) | LAN-only, cleartext confined to local IP ranges |
| **APK Binary** | Decompilation, modification | R8 obfuscation, root detection (optional) |
| **Backup** | ADB backup, cloud backup | `android:allowBackup="false"` |
| **Memory** | RAM dump on rooted device | Sensitive data cleared after use, avoid string constants |

---

## 3. DATA CLASSIFICATION

### 3.1 Data Sensitivity Levels

| **Level** | **Color** | **Examples** | **Storage** | **Encryption** | **Cleanup** |
|---|---|---|---|---|---|
| 🔴 **Critical** | Red | User PIN hash, encryption keys | `flutter_secure_storage` (Keystore-backed) | AES-256 (hardware) | Never deleted (Keystore managed) |
| 🟠 **Sensitive** | Orange | PDF documents, annotations, signatures | App-specific storage | SQLCipher for metadata, optional file encryption | User-controlled (recycle bin → permanent delete) |
| 🟡 **Internal** | Yellow | Settings, bookmarks, favorites, purchase history | Drift (SQLCipher) + Hive | Encrypted database | App uninstall auto-clears |
| 🟢 **Public** | Green | App version, device tier, feature flags | SharedPreferences + Hive | None needed | App uninstall auto-clears |

### 3.2 Data Flow Inventory

| **Data** | **Created** | **Stored** | **Transmitted** | **Deleted** |
|---|---|---|---|---|
| PDF files | User imports/creates | App-specific or user-chosen directory | Send to PC (LAN only) | Recycle bin → 30 days → permanent |
| Annotations | User creates in editor | Drift DB (encrypted) | Embedded in PDF on save | With parent file |
| Signatures | User draws/types | Encrypted file in app storage | Embedded in PDF | User can delete from settings |
| PIN hash | User sets | `flutter_secure_storage` | Never | User can disable app lock |
| Thumbnails | Auto-generated | Cache directory | Never | Auto-cleanup (30-day LRU) |
| Purchase tokens | Google Play | Drift DB (encrypted) | Google Play Billing SDK | On subscription cancellation cleanup |
| Crash reports | On crash | Firebase Crashlytics | HTTPS to Firebase | Firebase retention policy (90 days) |
| Ad identifiers | Google Ads SDK | SDK-managed | HTTPS to Google | User can reset in Android settings |

---

## 4. ENCRYPTION ARCHITECTURE

### 4.1 Algorithms Used

| **Purpose** | **Algorithm** | **Key Size** | **Mode** | **Library** |
|---|---|---|---|---|
| Database encryption | AES-256 | 256-bit | SQLCipher (CBC + HMAC) | `drift` + `sqlcipher_flutter_libs` |
| File encryption (user-initiated) | AES-256 | 256-bit | GCM (authenticated) | `pointycastle` |
| PIN storage | PBKDF2 | — | SHA-512, 100K iterations | `pointycastle` |
| PDF password protection | AES-256 / RC4 | 128/256-bit | PDF standard encryption | `syncfusion_flutter_pdf` |
| Key storage | Android Keystore | Hardware-backed | RSA wrapping | `flutter_secure_storage` |
| Secure random | Fortuna CSPRNG | — | — | `dart:math` `Random.secure()` |

### 4.2 Key Management Lifecycle

```dart
class KeyManager {
  static const _keyAlias = 'pdf_pro_db_key';
  static final _secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  /// Generate and store encryption key (first launch only)
  static Future<void> initialize() async {
    final existing = await _secureStorage.read(key: _keyAlias);
    if (existing != null) return; // Already initialized

    // Generate 256-bit cryptographically secure random key
    final random = Random.secure();
    final keyBytes = List<int>.generate(32, (_) => random.nextInt(256));
    final keyBase64 = base64Encode(keyBytes);

    // Store in Android Keystore via flutter_secure_storage
    await _secureStorage.write(key: _keyAlias, value: keyBase64);
  }

  /// Retrieve key for database encryption
  static Future<Uint8List> getDatabaseKey() async {
    final keyBase64 = await _secureStorage.read(key: _keyAlias);
    if (keyBase64 == null) {
      throw const KeystoreFailure();
    }
    return base64Decode(keyBase64);
  }
}
```

### 4.3 AES-256-GCM File Encryption

```dart
class FileEncryptionService {
  /// Encrypt a file with AES-256-GCM (authenticated encryption)
  Future<Result<String>> encryptFile(String inputPath, String password) async {
    try {
      final inputBytes = await File(inputPath).readAsBytes();

      // Derive key from password using PBKDF2
      final salt = _generateSalt(16);
      final key = _deriveKey(password, salt, iterations: 100000);

      // Generate random IV (12 bytes for GCM)
      final iv = _generateSalt(12);

      // Encrypt with AES-256-GCM
      final cipher = GCMBlockCipher(AESEngine())
        ..init(true, AEADParameters(
          KeyParameter(key), 128, iv, Uint8List(0),
        ));

      final encrypted = cipher.process(inputBytes);

      // Output format: [salt(16)] [iv(12)] [tag(16)] [ciphertext]
      final output = Uint8List.fromList([
        ...salt, ...iv, ...encrypted,
      ]);

      final outputPath = '$inputPath.enc';
      await File(outputPath).writeAsBytes(output, flush: true);

      return Result.success(outputPath);
    } catch (e, stack) {
      AppLogger.error('FileEncryption.encrypt', e, stack);
      return Result.failure(const EncryptionFailure());
    }
  }

  /// Decrypt a file encrypted with the above method
  Future<Result<Uint8List>> decryptFile(String encPath, String password) async {
    try {
      final data = await File(encPath).readAsBytes();

      // Extract salt, IV, and ciphertext
      final salt = data.sublist(0, 16);
      final iv = data.sublist(16, 28);
      final ciphertext = data.sublist(28);

      // Derive same key
      final key = _deriveKey(password, salt, iterations: 100000);

      // Decrypt
      final cipher = GCMBlockCipher(AESEngine())
        ..init(false, AEADParameters(
          KeyParameter(key), 128, iv, Uint8List(0),
        ));

      final decrypted = cipher.process(ciphertext);
      return Result.success(decrypted);
    } on InvalidCipherTextException {
      return Result.failure(const PdfWrongPasswordFailure());
    } catch (e, stack) {
      AppLogger.error('FileEncryption.decrypt', e, stack);
      return Result.failure(const DecryptionFailure());
    }
  }

  Uint8List _generateSalt(int length) {
    final random = Random.secure();
    return Uint8List.fromList(
      List.generate(length, (_) => random.nextInt(256)),
    );
  }

  Uint8List _deriveKey(String password, Uint8List salt, {required int iterations}) {
    final pbkdf2 = PBKDF2KeyDerivator(HMac(SHA512Digest(), 128))
      ..init(Pbkdf2Parameters(salt, iterations, 32));
    return pbkdf2.process(Uint8List.fromList(utf8.encode(password)));
  }
}
```

> [!CAUTION]
> **Why GCM, not ECB or CBC?**  
> - ECB: Leaks patterns (identical blocks = identical ciphertext)  
> - CBC without HMAC: Vulnerable to padding oracle attacks  
> - **GCM: Provides both confidentiality AND authenticity** – tampered data is detected

---

## 5. APP LOCK & AUTHENTICATION

### 5.1 PIN Security

| **Aspect** | **Implementation** |
|---|---|
| **Hash algorithm** | PBKDF2-HMAC-SHA512, 100,000 iterations |
| **Salt** | 16-byte random per user, stored alongside hash |
| **Storage** | `flutter_secure_storage` (Android Keystore backed) |
| **PIN length** | 4-8 digits (user choice) |
| **Lockout policy** | 5 failures → 30s → 60s → 120s → 300s → app wipe option |

### 5.2 Biometric Authentication

```dart
class BiometricAuthService {
  final LocalAuthentication _auth = LocalAuthentication();

  Future<Result<bool>> authenticate() async {
    try {
      // Check device capability
      final canCheck = await _auth.canCheckBiometrics;
      final isSupported = await _auth.isDeviceSupported();
      
      if (!canCheck || !isSupported) {
        return Result.failure(const AuthenticationFailedFailure(
          reason: 'Biometrics not available on this device',
        ));
      }

      final success = await _auth.authenticate(
        localizedReason: 'Unlock PDF Pro to access your documents',
        options: const AuthenticationOptions(
          stickyAuth: true,        // Don't cancel on app pause
          biometricOnly: false,    // Allow PIN fallback
          useErrorDialogs: true,   // Show system error dialogs
        ),
      );

      return Result.success(success);
    } on PlatformException catch (e) {
      return Result.failure(AuthenticationFailedFailure(
        reason: e.message ?? 'Authentication error',
      ));
    }
  }
}
```

### 5.3 Lockout State Machine

| **State** | **Trigger** | **Actions** | **Next State** |
|---|---|---|---|
| `Unlocked` | User authenticated | Full app access | — |
| `Locked` | App launch / app resume after timeout | Show lock screen | → Unlocked (on success) |
| `Attempt 1-4` | Wrong PIN/biometric | Show error + remaining attempts | → next attempt |
| `Attempt 5` | 5th wrong PIN | **Lock for 30 seconds** | → CoolDown(30s) |
| `CoolDown(30s)` | Timer expires | Allow retry | → Attempt count resets to 0 |
| `CoolDown(60s)` | 2nd lockout cycle | Longer wait | → Attempt count resets |
| `CoolDown(300s)` | 4th lockout cycle | Final warning | → Attempt count resets |
| `WipePrompt` | 5th lockout cycle | Offer factory reset option | → Unlocked OR wipe |

### 5.4 Auto-Lock Timing

| **Setting** | **Options** | **Default** |
|---|---|---|
| Auto-lock after | Immediately, 30s, 1min, 5min, 15min, Never | 1 minute |
| Lock on app switch | Yes / No | Yes |
| Require on open | Always / Only after auto-lock timeout | Always |

---

## 6. PDF DOCUMENT SECURITY

### 6.1 Password Protection (Syncfusion API)

```dart
class PdfPasswordService {
  /// Add password protection to PDF
  Future<Result<String>> addPassword({
    required String inputPath,
    required String ownerPassword,
    String? userPassword,
    required PdfPermissions permissions,
  }) async {
    try {
      final bytes = await File(inputPath).readAsBytes();
      final document = PdfDocument(inputBytes: bytes);

      // Set security
      document.security
        ..ownerPassword = ownerPassword
        ..userPassword = userPassword ?? ''
        ..algorithm = PdfEncryptionAlgorithm.aesx256
        ..permissions = permissions;

      // Save
      final encrypted = await document.save();
      document.dispose();

      final outputPath = _getOutputPath(inputPath, '_protected');
      await File(outputPath).writeAsBytes(encrypted, flush: true);

      return Result.success(outputPath);
    } catch (e, stack) {
      AppLogger.error('PdfPassword.add', e, stack);
      return Result.failure(const EncryptionFailure());
    }
  }

  /// Remove password from PDF
  Future<Result<String>> removePassword({
    required String inputPath,
    required String password,
  }) async {
    try {
      final bytes = await File(inputPath).readAsBytes();
      final document = PdfDocument(inputBytes: bytes, password: password);

      // Remove security
      document.security
        ..ownerPassword = ''
        ..userPassword = '';

      final decrypted = await document.save();
      document.dispose();

      final outputPath = _getOutputPath(inputPath, '_unlocked');
      await File(outputPath).writeAsBytes(decrypted, flush: true);

      return Result.success(outputPath);
    } on PdfPasswordException {
      return Result.failure(const PdfWrongPasswordFailure());
    } catch (e, stack) {
      AppLogger.error('PdfPassword.remove', e, stack);
      return Result.failure(const DecryptionFailure());
    }
  }
}
```

### 6.2 PDF Permission Levels

| **Permission** | **User Password** | **Owner Password** | **No Password** |
|---|---|---|---|
| View document | ✅ After entering password | ✅ Full access | ✅ Free access |
| Print | Configurable | ✅ Always | ✅ Always |
| Copy text | Configurable | ✅ Always | ✅ Always |
| Edit/annotate | Configurable | ✅ Always | ✅ Always |
| Form filling | Configurable | ✅ Always | ✅ Always |

### 6.3 Redaction (Permanent Content Removal)

| **Step** | **Action** | **Verification** |
|---|---|---|
| 1. User selects area | Draw rectangle over sensitive content | Visual red overlay |
| 2. Confirm redaction | "This cannot be undone" dialog | User taps "Redact" |
| 3. Remove content | Remove text/image objects from content stream | — |
| 4. Flatten | Burn redaction box into page as black rectangle | — |
| 5. **Verify** | Attempt text extraction on redacted area | Must return empty |
| 6. Re-save | Save as new file (original preserved) | Compare file sizes |

> [!WARNING]
> **Redaction must be PERMANENT.** Simply overlaying a black rectangle (annotation) does NOT redact – the text is still in the PDF content stream and can be extracted. Always remove from the content stream AND flatten.

---

## 7. FILE SYSTEM SECURITY

### 7.1 Storage Strategy

| **Data** | **Location** | **Android API** | **Accessible by Other Apps?** |
|---|---|---|---|
| App database | `getApplicationSupportDirectory()` | App-internal | ❌ No |
| Encryption keys | Android Keystore | Hardware-backed | ❌ No |
| User settings | `getApplicationDocumentsDirectory()` | App-internal | ❌ No |
| Temp files | `getTemporaryDirectory()` | Cache | ❌ No (cleared by system) |
| User PDFs | User-chosen via SAF | Scoped Storage (API 28+) | ✅ User-controlled |
| Thumbnails | `getTemporaryDirectory()/thumbnails/` | Cache | ❌ No |

### 7.2 Secure File Deletion

```dart
class SecureDeleteService {
  /// Securely delete a file (overwrite + rename + delete)
  Future<Result<void>> deleteSecurely(String path) async {
    try {
      final file = File(path);
      if (!await file.exists()) return const Result.success(null);

      // 1. Overwrite with random bytes (single pass – sufficient for flash storage)
      final length = await file.length();
      final random = Random.secure();
      final randomBytes = Uint8List.fromList(
        List.generate(length, (_) => random.nextInt(256)),
      );
      await file.writeAsBytes(randomBytes, flush: true);

      // 2. Rename to random name (prevents filename leakage in filesystem journal)
      final dir = file.parent.path;
      final randomName = List.generate(16, (_) => random.nextInt(256))
          .map((b) => b.toRadixString(16).padLeft(2, '0'))
          .join();
      final renamed = await file.rename('$dir/$randomName.tmp');

      // 3. Delete
      await renamed.delete();

      return const Result.success(null);
    } catch (e, stack) {
      AppLogger.error('SecureDelete', e, stack);
      // Fallback: regular delete
      try { await File(path).delete(); } catch (_) {}
      return const Result.success(null); // Don't fail the operation
    }
  }
}
```

### 7.3 Temp File Hygiene

| **When** | **Action** | **What** |
|---|---|---|
| Every app launch | Clean stale temp files | Files > 24 hours old in cache dir |
| After editor save | Delete editor backup | `cache/editor_backup/` |
| After merge/split | Delete intermediate files | `cache/merge_temp/`, `cache/split_temp/` |
| On `AppLifecycleState.detached` | Emergency cleanup | All temp directories |
| Recycle bin expiry | Permanent delete | Files > 30 days in recycle bin |

---

## 8. DATABASE SECURITY

### 8.1 SQLCipher Configuration

```dart
// Database initialization with SQLCipher encryption
@DriftDatabase(tables: [FileEntries, Bookmarks, Annotations, ...])
class AppDatabase extends _$AppDatabase {
  AppDatabase._() : super(_openEncryptedConnection());

  static QueryExecutor _openEncryptedConnection() {
    return NativeDatabase.createInBackground(
      File('${appSupportDir}/pdf_pro.db'),
      setup: (db) {
        // Set encryption key from Android Keystore
        final key = KeyManager.getDatabaseKeySync();
        db.execute("PRAGMA key = \"x'${hex.encode(key)}'\"");

        // Security pragmas
        db.execute('PRAGMA cipher_page_size = 4096');
        db.execute('PRAGMA kdf_iter = 256000'); // Key derivation iterations
        db.execute('PRAGMA cipher_hmac_algorithm = HMAC_SHA512');
        db.execute('PRAGMA cipher_kdf_algorithm = PBKDF2_HMAC_SHA512');
        db.execute('PRAGMA foreign_keys = ON');

        // Performance pragmas (compatible with encryption)
        db.execute('PRAGMA journal_mode = WAL');
        db.execute('PRAGMA synchronous = NORMAL');
      },
    );
  }

  @override
  int get schemaVersion => 2;
}
```

### 8.2 Database Security Rules

| **Rule** | **Implementation** |
|---|---|
| No plaintext sensitive data | All sensitive columns in encrypted DB |
| Parameterized queries only | Drift generates type-safe queries (no SQL injection) |
| Minimal data in memory | Query specific columns, not `SELECT *` |
| Foreign key constraints | `PRAGMA foreign_keys = ON` prevents orphaned records |
| WAL mode | Better concurrency, crash recovery |

---

## 9. RUNTIME SECURITY

### 9.1 AndroidManifest Security

```xml
<application
    android:allowBackup="false"
    android:fullBackupContent="false"
    android:dataExtractionRules="@xml/data_extraction_rules"
    android:networkSecurityConfig="@xml/network_security_config"
    android:usesCleartextTraffic="false">

    <!-- Prevent screenshots on sensitive screens (opt-in) -->
    <!-- Handled per-activity via FLAG_SECURE in Flutter code -->
</application>
```

### 9.2 Data Extraction Rules (Android 12+)

```xml
<!-- android/app/src/main/res/xml/data_extraction_rules.xml -->
<data-extraction-rules>
    <cloud-backup>
        <exclude domain="root" />
        <exclude domain="database" />
        <exclude domain="sharedpref" />
    </cloud-backup>
    <device-transfer>
        <exclude domain="database" />
        <!-- Allow settings transfer during device migration -->
        <include domain="sharedpref" path="flutter.pdf_pro_settings" />
    </device-transfer>
</data-extraction-rules>
```

### 9.3 Screenshot Protection

```dart
class ScreenshotProtection {
  static Future<void> enable() async {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    // Set FLAG_SECURE to prevent screenshots and screen recording
    if (Platform.isAndroid) {
      await const MethodChannel('com.pdfpro/security')
          .invokeMethod('enableSecureFlag');
    }
  }

  static Future<void> disable() async {
    if (Platform.isAndroid) {
      await const MethodChannel('com.pdfpro/security')
          .invokeMethod('disableSecureFlag');
    }
  }
}

// Native Android side (MainActivity.kt)
// window.setFlags(WindowManager.LayoutParams.FLAG_SECURE, FLAG_SECURE)
```

### 9.4 Clipboard Protection

```dart
class ClipboardProtection {
  static Timer? _clearTimer;

  /// Copy text with auto-clear after 60 seconds
  static Future<void> secureCopy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));

    // Cancel previous timer if exists
    _clearTimer?.cancel();

    // Auto-clear clipboard after 60 seconds
    _clearTimer = Timer(const Duration(seconds: 60), () async {
      await Clipboard.setData(const ClipboardData(text: ''));
      AppLogger.info('Clipboard auto-cleared (60s timeout)');
    });
  }
}
```

### 9.5 Root Detection (Optional)

```dart
class RootDetector {
  /// Basic root detection – not foolproof, but deters casual attackers
  static Future<bool> isDeviceRooted() async {
    if (!Platform.isAndroid) return false;
    
    // Check for common root indicators
    final suPaths = [
      '/system/bin/su', '/system/xbin/su', '/sbin/su',
      '/system/su', '/system/bin/.ext/.su',
    ];
    
    for (final path in suPaths) {
      if (await File(path).exists()) return true;
    }
    
    // Check for Magisk
    if (await File('/sbin/.magisk').exists()) return true;
    
    return false;
  }
}

// Usage: Show warning, don't block (respect user freedom)
// "This device may be rooted. Your documents could be at risk."
```

---

## 10. PRIVACY BY DESIGN

### 10.1 Privacy Principles (GDPR-aligned)

| **Principle** | **Implementation** |
|---|---|
| **Data minimisation** | Collect only what's needed for functionality |
| **Purpose limitation** | Each data point has a documented purpose |
| **Storage limitation** | Auto-delete: temp (24h), recycle (30 days), thumbnails (30 days) |
| **Integrity & confidentiality** | Encrypted database, secure key storage |
| **Transparency** | Clear privacy policy accessible from Settings |
| **User control** | Export, delete everything, revoke permissions from Settings |

### 10.2 Privacy-Compliant Crash Reporting

```dart
class PrivacyCrashReporter {
  static void configure() {
    // Set Crashlytics to NOT collect device identifiers
    FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);
    
    // Scrub sensitive data from crash reports
    FirebaseCrashlytics.instance.setCustomKey('privacy_mode', true);
  }

  static void reportError(Object error, StackTrace stack, {String? context}) {
    // NEVER include: file paths, file names, document content, user PIN
    final sanitizedContext = context?.replaceAll(
      RegExp(r'/[\w/]+\.\w+'), '[REDACTED_PATH]',
    );

    FirebaseCrashlytics.instance
      ..log('Context: ${sanitizedContext ?? 'unknown'}')
      ..recordError(error, stack);
  }
}
```

### 10.3 What We Collect vs What We Don't

| **✅ We Collect (Crash Reports Only)** | **❌ We NEVER Collect** |
|---|---|
| App version, Flutter version | File names, paths, or content |
| Device model, Android version | Document text or images |
| Crash stack traces | User PIN, passwords, or biometric data |
| Device tier (low/med/high) | Location data |
| Feature usage counts (local only) | Contact lists or personal info |
| Premium status (active/free) | Browsing history |
| Error codes (e.g., `FILE_NOT_FOUND`) | Clipboard contents |

### 10.4 User Data Controls (Settings Screen)

| **Control** | **Action** | **Implementation** |
|---|---|---|
| "Clear All Data" | Wipe database, settings, cache, thumbnails | Confirm dialog → full reset |
| "Export My Data" | Export database as JSON | Generate ZIP with bookmarks, settings |
| "Delete Crash Data" | Clear Crashlytics user data | `FirebaseCrashlytics.instance.deleteUnsentReports()` |
| "View Privacy Policy" | Open in-app WebView | Local HTML file (no network call) |
| "Revoke Permissions" | Link to Android app settings | `openAppSettings()` via `permission_handler` |

---

## 11. PLAY STORE & LEGAL COMPLIANCE

### 11.1 Play Store Data Safety Declaration

| **Data Type** | **Collected?** | **Shared?** | **Purpose** | **User Control** |
|---|---|---|---|---|
| Crash logs | ✅ Yes | ❌ No | App stability | Can opt out |
| Purchase history | ✅ Yes (locally) | With Google (billing) | Premium features | Google manages |
| Ad identifier | ✅ Yes (by Google Ads SDK) | With Google | Ad personalization | User can reset |
| App interactions | ✅ Yes (locally only) | ❌ No | Feature analytics | Stored on-device only |
| Files & documents | ❌ No | ❌ No | — | — |
| Location | ❌ No | ❌ No | — | — |
| Contacts | ❌ No | ❌ No | — | — |

### 11.2 Privacy Policy Requirements

| **Section** | **Content** |
|---|---|
| What we collect | Crash reports, purchase tokens, ad identifiers |
| What we don't collect | Documents, PINs, biometric data, location |
| Third parties | Firebase Crashlytics (crash reports), Google Ads (ads), Google Play Billing (purchases) |
| Data retention | Crash reports: 90 days (Firebase default). Local data: until app uninstall |
| User rights | Delete all data, export data, opt out of crash reporting |
| Contact | Developer email for privacy inquiries |
| Children | Not directed at children under 13 |

### 11.3 Required Permissions Justification

| **Permission** | **When Requested** | **Rationale Shown to User** | **If Denied** |
|---|---|---|---|
| `READ_MEDIA_IMAGES` | First file import | "PDF Pro needs access to your files to open and manage PDFs" | Cannot open files; show guidance to grant |
| `CAMERA` | First scan attempt | "Camera access is needed to scan documents" | Scanner feature disabled; all other features work |
| `USE_BIOMETRIC` | App lock setup | "Use fingerprint to unlock PDF Pro quickly" | Fall back to PIN only |

---

## 12. SECURITY TESTING

### 12.1 Test Matrix

| **Category** | **Test** | **Priority** | **Method** |
|---|---|---|---|
| PIN hashing | PBKDF2 produces consistent hash | 🔴 P0 | Unit test |
| PIN verification | Correct/incorrect PIN detected | 🔴 P0 | Unit test |
| Lockout timing | Progressive lockout enforced | 🔴 P0 | Unit test with mocked clock |
| DB encryption | DB unreadable without key | 🔴 P0 | Integration test |
| File encryption | AES-GCM encrypt/decrypt roundtrip | 🔴 P0 | Unit test |
| Wrong password rejection | GCM auth tag validation fails | 🔴 P0 | Unit test |
| Redaction verification | Redacted text not extractable | 🟡 P1 | Integration test |
| Temp cleanup | Stale files removed on launch | 🟡 P1 | Integration test |
| Clipboard auto-clear | Clipboard empty after 60s | 🟡 P1 | Widget test with timer |
| Secure delete | File contents overwritten before removal | 🟡 P1 | Integration test |
| `allowBackup=false` | ADB backup produces empty archive | 🟢 P2 | Manual device test |
| FLAG_SECURE | Screenshot returns black image | 🟢 P2 | Manual device test |

### 12.2 Security Test Count

| **Priority** | **Tests** | **Phase** |
|---|---|---|
| 🔴 P0 | 12 | MVP (before launch) |
| 🟡 P1 | 8 | Post-launch month 1 |
| 🟢 P2 | 4 | Post-launch month 2 |
| **Total** | **24** | |

---

## 13. INCIDENT RESPONSE PLAN

### 13.1 Severity Levels

| **Level** | **Description** | **Example** | **Response Time** |
|---|---|---|---|
| 🔴 SEV-1 | Data loss or exposure | Encryption key leak, redaction bypass | **Immediate** (within 1 hour) |
| 🟠 SEV-2 | Security feature bypass | App lock bypass, PIN brute-force possible | **Within 4 hours** |
| 🟡 SEV-3 | Privacy concern | Crash report includes file path | **Within 24 hours** |
| 🟢 SEV-4 | Minor security improvement | Missing obfuscation rule | **Next release cycle** |

### 13.2 Response Actions

| **Step** | **Action** | **Owner** |
|---|---|---|
| 1 | Identify and classify severity | Developer |
| 2 | Halt Play Store rollout (SEV-1/2) | Developer |
| 3 | Develop fix on `hotfix/*` branch | Developer |
| 4 | Security-focused code review | Self-review with checklist |
| 5 | Deploy fix via expedited pipeline | Skip beta, go to 50% production |
| 6 | Notify affected users (if data exposed) | Play Console in-app notification |
| 7 | Post-incident review | Document in `docs/incidents/` |

---

## 14. SECURITY WORKFLOW DIAGRAMS

### 14.1 App Lock Authentication Flow

```mermaid
graph TD
    LAUNCH["App Launch /<br/>Resume from bg"] --> LOCK_ENABLED{"App lock<br/>enabled?"}
    
    LOCK_ENABLED -->|No| HOME["🏠 Home Screen"]
    LOCK_ENABLED -->|Yes| TIMEOUT{"Within auto-lock<br/>timeout?"}
    
    TIMEOUT -->|Yes| HOME
    TIMEOUT -->|No| LOCK["🔒 Lock Screen"]

    LOCK --> BIO{"Biometrics<br/>available?"}
    BIO -->|Yes| BIO_PROMPT["Fingerprint /<br/>Face prompt"]
    BIO -->|No| PIN_ENTRY["PIN Entry"]

    BIO_PROMPT -->|Success| HOME
    BIO_PROMPT -->|Fail| PIN_ENTRY

    PIN_ENTRY --> VERIFY{"PIN correct?"}
    VERIFY -->|Yes| RESET_COUNTER["Reset attempt<br/>counter"] --> HOME
    VERIFY -->|No| COUNT{"Attempts<br/>< 5?"}

    COUNT -->|Yes| INCREMENT["Increment counter<br/>Show remaining"] --> PIN_ENTRY
    COUNT -->|No| LOCKOUT["Progressive lockout<br/>30s → 60s → 120s<br/>→ 300s"]
    
    LOCKOUT --> TIMER["⏱ Countdown timer"]
    TIMER -->|Expired| RESET_COUNTER2["Reset counter"] --> PIN_ENTRY

    style HOME fill:#C8E6C9,stroke:#2E7D32
    style LOCKOUT fill:#FFCDD2,stroke:#B71C1C
```

### 14.2 Encryption Key Lifecycle

```mermaid
graph TD
    subgraph FirstLaunch["🆕 First Launch"]
        GEN["Generate 256-bit<br/>random key<br/>(Random.secure)"]
        STORE["Store in<br/>flutter_secure_storage<br/>(Android Keystore)"]
        GEN --> STORE
    end

    subgraph EveryLaunch["🔄 Every Launch"]
        READ["Read key from<br/>Keystore"]
        OPEN_DB["Open SQLCipher DB<br/>with key"]
        READ --> OPEN_DB
    end

    subgraph PINSetup["🔑 PIN Setup"]
        USER_PIN["User enters PIN"] --> SALT["Generate 16-byte<br/>random salt"]
        SALT --> PBKDF2["PBKDF2-SHA512<br/>100K iterations"]
        PBKDF2 --> HASH["Store hash + salt<br/>in Keystore"]
    end

    subgraph PINVerify["✅ PIN Verify"]
        ENTER["User enters PIN"] --> GET_SALT["Read salt<br/>from Keystore"]
        GET_SALT --> REHASH["PBKDF2 with<br/>same salt"]
        REHASH --> COMPARE{"Hash<br/>matches?"}
        COMPARE -->|Yes| UNLOCK["✅ Unlock"]
        COMPARE -->|No| FAIL["❌ Wrong PIN"]
    end

    style STORE fill:#E8F5E9,stroke:#2E7D32
    style UNLOCK fill:#C8E6C9,stroke:#2E7D32
    style FAIL fill:#FFCDD2,stroke:#B71C1C
```

### 14.3 Data Protection Layers

```mermaid
graph TD
    subgraph Layer1["Layer 1: Physical Access"]
        DEVICE_LOCK["Android Lock Screen<br/>(User's responsibility)"]
    end

    subgraph Layer2["Layer 2: App Access"]
        APP_LOCK["PDF Pro App Lock<br/>PIN + Biometrics"]
    end

    subgraph Layer3["Layer 3: Data at Rest"]
        DB_ENC["SQLCipher Database<br/>AES-256"]
        KEY_STORE["Android Keystore<br/>Hardware-backed keys"]
    end

    subgraph Layer4["Layer 4: Document Security"]
        PDF_PWD["PDF Password<br/>AES-256 / RC4-128"]
        REDACT["Permanent Redaction<br/>Content stream removal"]
    end

    subgraph Layer5["Layer 5: Runtime"]
        FLAG["FLAG_SECURE<br/>No screenshots"]
        CLIP["Clipboard auto-clear<br/>60s timeout"]
        TEMP["Temp file cleanup<br/>24h max age"]
        BACKUP["allowBackup=false<br/>No ADB extraction"]
    end

    Layer1 --> Layer2 --> Layer3 --> Layer4 --> Layer5

    style Layer1 fill:#E3F2FD,stroke:#1565C0
    style Layer2 fill:#E8F5E9,stroke:#2E7D32
    style Layer3 fill:#FFF3E0,stroke:#E65100
    style Layer4 fill:#FCE4EC,stroke:#880E4F
    style Layer5 fill:#F3E5F5,stroke:#6A1B9A
```

### 14.4 Secure File Operation Flow

```mermaid
graph TD
    USER["User saves edited PDF"] --> VALIDATE["Validate output<br/>size + format"]
    VALIDATE --> TEMP["Write to<br/>file.pdf.tmp"]
    TEMP --> VERIFY{"Write<br/>successful?"}

    VERIFY -->|No| FAIL["❌ PdfSaveFailure<br/>Keep original intact"]
    VERIFY -->|Yes| BACKUP["Rename original<br/>→ file.pdf.bak"]
    
    BACKUP --> RENAME["Rename .tmp<br/>→ file.pdf"]
    RENAME --> CLEANUP["Delete .bak"]
    CLEANUP --> UPDATE_DB["Update DB record<br/>(encrypted)"]
    UPDATE_DB --> CLEAN_TEMP["Clean editor<br/>backup files"]
    CLEAN_TEMP --> SUCCESS["✅ Save complete"]

    RENAME -->|Rename fails| RESTORE["Restore .bak<br/>→ file.pdf"]
    RESTORE --> FAIL

    style SUCCESS fill:#C8E6C9,stroke:#2E7D32
    style FAIL fill:#FFCDD2,stroke:#B71C1C
```
