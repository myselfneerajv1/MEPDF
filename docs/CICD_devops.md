# 🚀 PDF PRO Editor – CI/CD & DevOps Specification
## Complete Pipeline Architecture – Extended Edition

**Version:** 7.1.0 | **Last Updated:** March 2026  
**Context:** Offline-first Flutter app | Solo developer | ₹0 infra budget (free tiers only)  
**Source:** Synthesized from enhanced PRD, TAD, and UI/UX analysis documents

---

## 📋 TABLE OF CONTENTS
1. [DevOps Strategy Overview](#1-devops-strategy-overview)
2. [Repository & Branching Strategy](#2-repository--branching-strategy)
3. [Environment Architecture](#3-environment-architecture)
4. [GitHub Actions – Complete Pipeline](#4-github-actions--complete-pipeline)
5. [Fastlane Configuration](#5-fastlane-configuration)
6. [Code Quality Gates](#6-code-quality-gates)
7. [App Signing & Security](#7-app-signing--security)
8. [Build Variants & Flavors](#8-build-variants--flavors)
9. [Release Management](#9-release-management)
10. [Play Store Deployment](#10-play-store-deployment)
11. [Monitoring & Crash Reporting](#11-monitoring--crash-reporting)
12. [Dependency Management](#12-dependency-management)
13. [DevOps Workflow Diagrams](#13-devops-workflow-diagrams)

---

## 1. DEVOPS STRATEGY OVERVIEW

### 1.1 Design Decisions (Based on Project Analysis)

| **Decision** | **Choice** | **Rationale** |
|---|---|---|
| CI Platform | **GitHub Actions** | Free (2000 min/month), native GitHub integration |
| CD Platform | **Fastlane** | Industry standard for mobile, handles signing + screenshots |
| Alternative CI | **Codemagic** (fallback) | 500 free build min/month, purpose-built for Flutter |
| Crash Reporting | **Firebase Crashlytics** | Free, zero-backend needed (SDK-only, no Firebase project data) |
| Analytics | **Local-only logging** | Matches offline-first, privacy-focused philosophy |
| APK Distribution | **GitHub Releases** + **Play Store** | Free artifact hosting, production distribution |
| Code Quality | **dart analyze** + **dart format** + **custom_lint** | Zero-cost, enforces architecture rules |

### 1.2 Pipeline Philosophy

> [!IMPORTANT]
> This project is **offline-first with zero backend.** The CI/CD pipeline focuses exclusively on:
> - Code quality enforcement
> - Automated testing
> - Signed APK/AAB generation
> - Play Store deployment
> 
> There is **no server deployment, no API versioning, no database migration pipeline, no Docker**.

### 1.3 Cost Budget: ₹0

| **Service** | **Free Tier** | **What We Use** |
|---|---|---|
| GitHub Actions | 2000 min/month | CI pipeline (~15 min/build × ~60 builds = 900 min) |
| GitHub Releases | Unlimited | APK artifact storage |
| Firebase Crashlytics | Unlimited | Crash reports |
| Play Console | ₹1750 one-time (already paid) | Production distribution |
| Fastlane | Open-source | CD automation |

---

## 2. REPOSITORY & BRANCHING STRATEGY

### 2.1 Branch Model: Simplified Git Flow

| **Branch** | **Purpose** | **Merges To** | **Protection Rules** |
|---|---|---|---|
| `main` | Production-ready code | — | Require PR, require CI pass, require 1 approval (self for solo) |
| `develop` | Integration branch | `main` (via release) | Require CI pass |
| `feature/*` | New features | `develop` | None |
| `bugfix/*` | Bug fixes | `develop` | None |
| `hotfix/*` | Emergency fixes | `main` + `develop` | None |
| `release/*` | Release preparation | `main` + `develop` | Require all CI + manual approval |

### 2.2 Branch Naming Convention

```
feature/FR-101-pdf-viewer-basic
feature/UI-06-home-dashboard
bugfix/fix-merge-crash-on-empty-list
hotfix/1.0.1-fix-crash-on-startup
release/1.0.0
release/1.1.0
```

### 2.3 Commit Message Convention (Conventional Commits)

```
<type>(<scope>): <description>

feat(viewer): add page navigation with gestures
fix(editor): prevent crash when saving empty annotation
perf(merge): reduce memory usage by streaming pages
docs(readme): update installation instructions
test(security): add PBKDF2 hash verification tests
refactor(database): migrate from Isar to Drift
ci(actions): add coverage threshold check
chore(deps): bump riverpod to 2.5.1
```

| **Type** | **When** | **Triggers** |
|---|---|---|
| `feat` | New feature | Changelog entry (MINOR version) |
| `fix` | Bug fix | Changelog entry (PATCH version) |
| `perf` | Performance improvement | Changelog entry |
| `refactor` | Code restructure | No changelog |
| `test` | Tests only | No changelog |
| `ci` | CI/CD changes | No changelog |
| `docs` | Documentation | No changelog |
| `chore` | Maintenance | No changelog |

### 2.4 `.gitignore` (Flutter-specific)

```gitignore
# Flutter/Dart
.dart_tool/
.packages
build/
*.g.dart
*.freezed.dart
*.drift.dart
.flutter-plugins
.flutter-plugins-dependencies

# IDE
.idea/
.vscode/
*.iml

# Android
android/.gradle/
android/local.properties
android/key.properties
*.jks
*.keystore

# macOS/iOS (not needed for Android-only)
ios/
macos/

# Coverage
coverage/
lcov.info

# Generated (rebuild with build_runner)
lib/**/*.g.dart
lib/**/*.freezed.dart

# Environment
.env
.env.*
!.env.example

# Secrets
secrets/
```

---

## 3. ENVIRONMENT ARCHITECTURE

### 3.1 Build Environments

| **Environment** | **Dart Define** | **Use Case** | **Signing** | **Ads** | **Logging** | **DB Encryption** |
|---|---|---|---|---|---|---|
| `debug` | `ENV=debug` | Local development | Debug key | Test ads (always show) | ALL (verbose) | ❌ Off |
| `staging` | `ENV=staging` | QA / beta testing | Release key | Test ads | INFO + ERROR | ✅ On |
| `release` | `ENV=release` | Play Store production | Release key | Production ads | ERROR only | ✅ On |
| `profile` | `ENV=profile` | Performance testing | Debug key | None | PERF metrics | ❌ Off |

### 3.2 Environment Configuration

```dart
// lib/core/config/app_config.dart
enum AppEnvironment { debug, staging, release, profile }

class AppConfig {
  static late final AppEnvironment environment;
  
  static void init() {
    const env = String.fromEnvironment('ENV', defaultValue: 'debug');
    environment = AppEnvironment.values.firstWhere(
      (e) => e.name == env,
      orElse: () => AppEnvironment.debug,
    );
  }
  
  static bool get isDebug => environment == AppEnvironment.debug;
  static bool get isRelease => environment == AppEnvironment.release;
  static bool get showTestAds => environment != AppEnvironment.release;
  static bool get encryptDatabase => environment != AppEnvironment.debug;
  static bool get verboseLogging => environment == AppEnvironment.debug;
  
  // Ad Unit IDs
  static String get bannerAdId => isRelease 
    ? 'ca-app-pub-XXXX/YYYY'  // Production
    : 'ca-app-pub-3940256099942544/6300978111'; // Test
    
  static String get interstitialAdId => isRelease
    ? 'ca-app-pub-XXXX/ZZZZ'
    : 'ca-app-pub-3940256099942544/1033173712'; // Test
    
  static String get rewardedAdId => isRelease
    ? 'ca-app-pub-XXXX/WWWW'
    : 'ca-app-pub-3940256099942544/5224354917'; // Test
}
```

### 3.3 Build Commands per Environment

```bash
# Development
flutter run --dart-define=ENV=debug

# Staging APK (for beta testers)
flutter build apk --release --dart-define=ENV=staging

# Production AAB (for Play Store)
flutter build appbundle --release --dart-define=ENV=release

# Performance profiling
flutter run --profile --dart-define=ENV=profile
```

---

## 4. GITHUB ACTIONS – COMPLETE PIPELINE

### 4.1 CI Pipeline (Every Push & PR)

```yaml
# .github/workflows/ci.yml
name: CI Pipeline

on:
  push:
    branches: [main, develop]
  pull_request:
    branches: [main, develop]

concurrency:
  group: ci-${{ github.ref }}
  cancel-in-progress: true

env:
  FLUTTER_VERSION: '3.24.0'
  JAVA_VERSION: '17'

jobs:
  # ─────────────────────────────────────────────
  # Job 1: Code Quality
  # ─────────────────────────────────────────────
  quality:
    name: 🔍 Code Quality
    runs-on: ubuntu-latest
    timeout-minutes: 10
    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Setup Flutter
        uses: subosito/flutter-action@v2
        with:
          flutter-version: ${{ env.FLUTTER_VERSION }}
          cache: true

      - name: Install dependencies
        run: flutter pub get

      - name: Verify formatting
        run: dart format --set-exit-if-changed .

      - name: Analyze code
        run: dart analyze --fatal-infos --fatal-warnings

      - name: Check for unused imports
        run: |
          dart pub global activate import_sorter
          dart pub global run import_sorter --no-comments --exit-if-changed

  # ─────────────────────────────────────────────
  # Job 2: Run build_runner (code generation)
  # ─────────────────────────────────────────────
  codegen:
    name: ⚙️ Code Generation
    runs-on: ubuntu-latest
    timeout-minutes: 10
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: ${{ env.FLUTTER_VERSION }}
          cache: true

      - run: flutter pub get

      - name: Run build_runner
        run: dart run build_runner build --delete-conflicting-outputs

      - name: Check for uncommitted generated files
        run: |
          if [ -n "$(git status --porcelain)" ]; then
            echo "::error::Generated files are out of date. Run 'dart run build_runner build' and commit."
            git diff --stat
            exit 1
          fi

  # ─────────────────────────────────────────────
  # Job 3: Unit & Widget Tests
  # ─────────────────────────────────────────────
  test:
    name: 🧪 Tests
    runs-on: ubuntu-latest
    needs: [codegen]
    timeout-minutes: 15
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: ${{ env.FLUTTER_VERSION }}
          cache: true

      - run: flutter pub get

      - name: Run tests with coverage
        run: flutter test --coverage --reporter=github

      - name: Check coverage threshold
        run: |
          sudo apt-get install -y lcov
          COVERAGE=$(lcov --summary coverage/lcov.info 2>/dev/null | grep "lines" | awk '{print $2}' | tr -d '%')
          echo "Coverage: ${COVERAGE}%"
          THRESHOLD=60
          if (( $(echo "$COVERAGE < $THRESHOLD" | bc -l) )); then
            echo "::error::Coverage ${COVERAGE}% is below ${THRESHOLD}% threshold"
            exit 1
          fi

      - name: Upload coverage to artifacts
        uses: actions/upload-artifact@v4
        with:
          name: coverage-report
          path: coverage/lcov.info
          retention-days: 7

  # ─────────────────────────────────────────────
  # Job 4: Build APK (only on main/develop)
  # ─────────────────────────────────────────────
  build:
    name: 🏗️ Build APK
    runs-on: ubuntu-latest
    needs: [quality, test]
    if: github.event_name == 'push'
    timeout-minutes: 20
    steps:
      - uses: actions/checkout@v4

      - uses: actions/setup-java@v4
        with:
          distribution: 'temurin'
          java-version: ${{ env.JAVA_VERSION }}

      - uses: subosito/flutter-action@v2
        with:
          flutter-version: ${{ env.FLUTTER_VERSION }}
          cache: true

      - run: flutter pub get

      - name: Build debug APK (develop branch)
        if: github.ref == 'refs/heads/develop'
        run: flutter build apk --debug --dart-define=ENV=debug

      - name: Build staging APK (main branch)
        if: github.ref == 'refs/heads/main'
        run: flutter build apk --release --dart-define=ENV=staging

      - name: Upload APK artifact
        uses: actions/upload-artifact@v4
        with:
          name: apk-${{ github.ref_name }}-${{ github.sha }}
          path: build/app/outputs/flutter-apk/*.apk
          retention-days: 14

      - name: Report APK size
        run: |
          APK_SIZE=$(stat -f%z build/app/outputs/flutter-apk/*.apk 2>/dev/null || stat -c%s build/app/outputs/flutter-apk/*.apk)
          APK_SIZE_MB=$(echo "scale=2; $APK_SIZE / 1048576" | bc)
          echo "### 📦 APK Size: ${APK_SIZE_MB} MB" >> $GITHUB_STEP_SUMMARY
          MAX_SIZE=58720256  # 56 MB
          if [ "$APK_SIZE" -gt "$MAX_SIZE" ]; then
            echo "::warning::APK size ${APK_SIZE_MB}MB exceeds 56MB target"
          fi
```

### 4.2 Release Pipeline (Tags Only)

```yaml
# .github/workflows/release.yml
name: Release Pipeline

on:
  push:
    tags: ['v*.*.*']

env:
  FLUTTER_VERSION: '3.24.0'
  JAVA_VERSION: '17'

jobs:
  release-build:
    name: 🚀 Release Build
    runs-on: ubuntu-latest
    timeout-minutes: 25
    steps:
      - uses: actions/checkout@v4

      - uses: actions/setup-java@v4
        with:
          distribution: 'temurin'
          java-version: ${{ env.JAVA_VERSION }}

      - uses: subosito/flutter-action@v2
        with:
          flutter-version: ${{ env.FLUTTER_VERSION }}
          cache: true

      - run: flutter pub get

      # Decode signing key from secrets
      - name: Decode Keystore
        env:
          KEYSTORE_BASE64: ${{ secrets.KEYSTORE_BASE64 }}
          KEY_PROPERTIES: ${{ secrets.KEY_PROPERTIES }}
        run: |
          echo "$KEYSTORE_BASE64" | base64 -d > android/app/upload-keystore.jks
          echo "$KEY_PROPERTIES" > android/key.properties

      # Build release AAB for Play Store
      - name: Build Release AAB
        run: flutter build appbundle --release --dart-define=ENV=release

      # Build release APK for GitHub Releases
      - name: Build Release APK
        run: flutter build apk --release --dart-define=ENV=release --split-per-abi

      # Report sizes
      - name: Report build sizes
        run: |
          echo "### 📦 Build Artifacts" >> $GITHUB_STEP_SUMMARY
          echo "| File | Size |" >> $GITHUB_STEP_SUMMARY
          echo "|---|---|" >> $GITHUB_STEP_SUMMARY
          for f in build/app/outputs/flutter-apk/*.apk build/app/outputs/bundle/release/*.aab; do
            SIZE=$(stat -c%s "$f" 2>/dev/null || echo 0)
            SIZE_MB=$(echo "scale=2; $SIZE / 1048576" | bc)
            echo "| $(basename $f) | ${SIZE_MB} MB |" >> $GITHUB_STEP_SUMMARY
          done

      # Create GitHub Release
      - name: Create GitHub Release
        uses: softprops/action-gh-release@v2
        with:
          generate_release_notes: true
          files: |
            build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
            build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk
            build/app/outputs/bundle/release/app-release.aab

      # Upload AAB for Fastlane deployment
      - name: Upload AAB for deployment
        uses: actions/upload-artifact@v4
        with:
          name: release-aab
          path: build/app/outputs/bundle/release/app-release.aab

  # ─────────────────────────────────────────────
  # Job 2: Deploy to Play Store
  # ─────────────────────────────────────────────
  deploy:
    name: 📱 Deploy to Play Store
    runs-on: ubuntu-latest
    needs: [release-build]
    environment: production
    steps:
      - uses: actions/checkout@v4

      - name: Download AAB
        uses: actions/download-artifact@v4
        with:
          name: release-aab
          path: build/

      - name: Setup Ruby (for Fastlane)
        uses: ruby/setup-ruby@v1
        with:
          ruby-version: '3.2'
          bundler-cache: true

      - name: Install Fastlane
        run: gem install fastlane

      - name: Decode Play Store credentials
        env:
          PLAY_STORE_JSON: ${{ secrets.PLAY_STORE_JSON_KEY }}
        run: echo "$PLAY_STORE_JSON" > android/play-store-key.json

      - name: Deploy to Internal Testing
        run: |
          cd android
          fastlane internal
```

---

## 5. FASTLANE CONFIGURATION

### 5.1 Fastfile

```ruby
# android/fastlane/Fastfile
default_platform(:android)

platform :android do

  # ─── Internal Testing Track ───
  desc "Deploy to Internal Testing track"
  lane :internal do
    upload_to_play_store(
      track: 'internal',
      aab: '../build/app/outputs/bundle/release/app-release.aab',
      json_key: 'play-store-key.json',
      skip_upload_metadata: true,
      skip_upload_changelogs: false,
      skip_upload_images: true,
      skip_upload_screenshots: true,
    )
  end

  # ─── Closed Beta Track ───
  desc "Promote Internal to Closed Beta"
  lane :beta do
    upload_to_play_store(
      track: 'internal',
      track_promote_to: 'beta',
      json_key: 'play-store-key.json',
      skip_upload_aab: true,
    )
  end

  # ─── Production Track ───
  desc "Promote Beta to Production (staged 20%)"
  lane :production do
    upload_to_play_store(
      track: 'beta',
      track_promote_to: 'production',
      json_key: 'play-store-key.json',
      skip_upload_aab: true,
      rollout: '0.2',  # 20% staged rollout
    )
  end

  # ─── Full Production Rollout ───
  desc "Expand production to 100%"
  lane :full_rollout do
    upload_to_play_store(
      track: 'production',
      json_key: 'play-store-key.json',
      skip_upload_aab: true,
      rollout: '1.0',
    )
  end

  # ─── Increment Version ───
  desc "Bump version code"
  lane :bump_version do |options|
    # Read current pubspec.yaml
    pubspec = File.read('../pubspec.yaml')
    current_version = pubspec.match(/version:\s*(\d+\.\d+\.\d+)\+(\d+)/)
    
    version_name = current_version[1]
    version_code = current_version[2].to_i + 1
    
    new_version = "#{version_name}+#{version_code}"
    pubspec.gsub!(/version:\s*\S+/, "version: #{new_version}")
    
    File.write('../pubspec.yaml', pubspec)
    UI.success("Version bumped to #{new_version}")
  end
end
```

### 5.2 Appfile

```ruby
# android/fastlane/Appfile
json_key_file("play-store-key.json")
package_name("com.pdfpro.editor")
```

---

## 6. CODE QUALITY GATES

### 6.1 Static Analysis Configuration

```yaml
# analysis_options.yaml
include: package:flutter_lints/flutter.yaml

analyzer:
  errors:
    missing_required_param: error
    missing_return: error
    dead_code: warning
    unused_import: warning
    unused_local_variable: warning
  exclude:
    - "**/*.g.dart"
    - "**/*.freezed.dart"
    - "**/*.drift.dart"
    - "test/**"

linter:
  rules:
    # Error prevention
    - avoid_print
    - avoid_relative_lib_imports
    - avoid_returning_null_for_future
    - avoid_slow_async_io
    - cancel_subscriptions
    - close_sinks
    - no_adjacent_strings_in_list
    - no_duplicate_case_values
    - prefer_void_to_null
    - throw_in_finally
    - unnecessary_statements
    
    # Style consistency
    - always_declare_return_types
    - annotate_overrides
    - avoid_empty_else
    - avoid_init_to_null
    - prefer_const_constructors
    - prefer_const_declarations
    - prefer_final_fields
    - prefer_final_locals
    - sort_constructors_first
    - sort_unnamed_constructors_first
    - use_key_in_widget_constructors
    
    # Architecture enforcement
    - depend_on_referenced_packages
    - implementation_imports
    - prefer_relative_imports
```

### 6.2 Quality Gates Matrix

| **Gate** | **Tool** | **Threshold** | **Blocking?** | **When** |
|---|---|---|---|---|
| Formatting | `dart format` | Zero changes needed | ✅ Yes | Every PR |
| Static analysis | `dart analyze` | Zero errors, zero warnings | ✅ Yes | Every PR |
| Unit tests | `flutter test` | All pass | ✅ Yes | Every PR |
| Coverage | `lcov` | ≥ 60% (MVP), ≥ 80% (post v1.1) | ✅ Yes | Every PR |
| Code generation | `build_runner` | All generated files up-to-date | ✅ Yes | Every PR |
| APK size | Custom script | ≤ 56 MB | ⚠️ Warning | Build job |
| Unused imports | `import_sorter` | Zero unused | ✅ Yes | Every PR |

### 6.3 Coverage Roadmap

| **Phase** | **Timeline** | **Target** | **Focus** |
|---|---|---|---|
| MVP (Sprint 1-7) | Days 1-120 | **60%** | Core logic, repositories, use cases |
| Post-Launch Month 1 | Days 121-150 | **65%** | Edge cases, error paths |
| Post-Launch Month 2 | Days 151-180 | **70%** | Widget tests, integration |
| Post-Launch Month 3 | Days 181-210 | **75%** | Premium flows, security |
| Steady State | Day 211+ | **80%** | Maintain or improve |

---

## 7. APP SIGNING & SECURITY

### 7.1 Keystore Management

```bash
# Generate upload keystore (RUN ONCE, store safely)
keytool -genkey -v \
  -keystore upload-keystore.jks \
  -keyalg RSA \
  -keysize 2048 \
  -validity 10000 \
  -alias upload \
  -storepass <STORE_PASSWORD> \
  -keypass <KEY_PASSWORD>
```

### 7.2 `key.properties` (NEVER commit to git)

```properties
# android/key.properties
storePassword=<STORE_PASSWORD>
keyPassword=<KEY_PASSWORD>
keyAlias=upload
storeFile=upload-keystore.jks
```

### 7.3 `build.gradle` Signing Config

```groovy
// android/app/build.gradle
def keystoreProperties = new Properties()
def keystorePropertiesFile = rootProject.file('key.properties')
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(new FileInputStream(keystorePropertiesFile))
}

android {
    signingConfigs {
        release {
            keyAlias keystoreProperties['keyAlias']
            keyPassword keystoreProperties['keyPassword']
            storeFile keystoreProperties['storeFile'] ? file(keystoreProperties['storeFile']) : null
            storePassword keystoreProperties['storePassword']
        }
    }
    buildTypes {
        release {
            signingConfig signingConfigs.release
            minifyEnabled true
            shrinkResources true
            proguardFiles getDefaultProguardFile('proguard-android-optimize.txt'), 'proguard-rules.pro'
        }
    }
}
```

### 7.4 GitHub Secrets Required

| **Secret Name** | **Content** | **How to Generate** |
|---|---|---|
| `KEYSTORE_BASE64` | Base64-encoded `.jks` | `base64 -w 0 upload-keystore.jks` |
| `KEY_PROPERTIES` | Contents of `key.properties` | Copy file contents |
| `PLAY_STORE_JSON_KEY` | Google Play Service Account JSON | Google Cloud Console → Service Account → JSON key |

### 7.5 Key Rotation Plan

| **When** | **Action** |
|---|---|
| **Yearly** | Rotate signing key via Play App Signing |
| **On compromise** | Immediately contact Google Play support for emergency key reset |
| **On team change** | Rotate all GitHub secrets, regenerate service account key |

---

## 8. BUILD VARIANTS & FLAVORS

### 8.1 Dart Define Matrix

| **Flag** | **Debug** | **Staging** | **Release** |
|---|---|---|---|
| `ENV` | debug | staging | release |
| Ads | Test units | Test units | Production units |
| Logging | Verbose (all) | Info + Error | Error only |
| DB encryption | Off | On | On |
| Performance overlay | Available | Hidden | Hidden |
| Developer menu | Visible | Hidden | Hidden |

### 8.2 Build Command Reference

```bash
# ─── Development ───
flutter run                                       # Default debug
flutter run --dart-define=ENV=debug               # Explicit debug

# ─── QA / Beta Testing ───
flutter build apk --release --dart-define=ENV=staging
flutter install                                   # Install on device

# ─── Production Release ───
flutter build appbundle --release --dart-define=ENV=release
# → Produces: build/app/outputs/bundle/release/app-release.aab

# ─── Split APK (for direct distribution) ───
flutter build apk --release --split-per-abi --dart-define=ENV=release
# → Produces: app-arm64-v8a-release.apk (~20MB)
#             app-armeabi-v7a-release.apk (~18MB)

# ─── Performance Profiling ───
flutter run --profile --dart-define=ENV=profile

# ─── Bundle Size Analysis ───
flutter build apk --release --dart-define=ENV=release --analyze-size
# → Opens devtools with treemap
```

---

## 9. RELEASE MANAGEMENT

### 9.1 Version Numbering: Semantic Versioning

```
MAJOR.MINOR.PATCH+BUILD_NUMBER
  1  .  0  .  0  +  1

Examples:
  1.0.0+1   → MVP launch
  1.0.1+2   → Bug fix
  1.1.0+3   → New feature (split PDF)
  2.0.0+10  → Major redesign
```

### 9.2 Release Checklist

```markdown
## Pre-Release Checklist

### Code
- [ ] All CI checks pass on `release/*` branch
- [ ] No TODO/FIXME in production code
- [ ] Version bumped in `pubspec.yaml`
- [ ] CHANGELOG.md updated
- [ ] Generated files re-built and committed

### Testing
- [ ] All unit tests pass
- [ ] Manual smoke test on physical device
- [ ] Test on minimum API level (28)
- [ ] Test on low-end device (2GB RAM)
- [ ] Test dark mode
- [ ] Test with no storage permission (graceful denial)
- [ ] Test fresh install (onboarding flow)
- [ ] Test upgrade from previous version

### Store
- [ ] Screenshots updated (if UI changed)
- [ ] Play Store listing reviewed
- [ ] Release notes written
- [ ] Privacy policy up-to-date

### Security
- [ ] ProGuard/R8 enabled and tested
- [ ] No API keys in source code
- [ ] `android:debuggable="false"` in release
- [ ] `android:allowBackup="false"` confirmed

### Post-Release
- [ ] Tag commit: `git tag -a v1.x.x -m "Release 1.x.x"`
- [ ] Monitor Crashlytics for 24h
- [ ] Monitor Play Console vitals for 48h
- [ ] Check ANR rate < 0.5%
- [ ] Check crash rate < 1%
```

### 9.3 Release Cadence

| **Phase** | **Frequency** | **Content** |
|---|---|---|
| MVP Development | No releases | Internal testing only |
| MVP Launch (v1.0.0) | One-time | Core features (31 screens) |
| Post-Launch Month 1-3 | **Bi-weekly** | Bug fixes, stability |
| Steady State | **Monthly** | New features + bug fixes |
| Hotfixes | **As needed** | Within 24h of critical bug report |

---

## 10. PLAY STORE DEPLOYMENT

### 10.1 Deployment Pipeline (Staged)

| **Stage** | **Track** | **Audience** | **Duration** | **Success Criteria** |
|---|---|---|---|---|
| 1 | Internal Testing | Developer only | 1 day | Smoke test passes |
| 2 | Closed Beta | 10-20 beta testers | 3-5 days | No crash reports, no critical bugs |
| 3 | Production (20%) | 20% of users | 3-7 days | Crash rate < 1%, ANR < 0.5% |
| 4 | Production (100%) | All users | Permanent | Stable metrics confirmed |

### 10.2 Rollback Strategy

| **Trigger** | **Action** | **Timeline** |
|---|---|---|
| Crash rate > 2% | Halt rollout | Immediate |
| Crash rate > 5% | Revert to previous version | Within 1 hour |
| ANR rate > 1% | Halt + investigate | Within 2 hours |
| Data loss reported | Emergency revert | Immediate |
| No issues after 7 days | Proceed to next rollout stage | Automatic |

---

## 11. MONITORING & CRASH REPORTING

### 11.1 Firebase Crashlytics Setup

```dart
// main.dart
void main() async {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();
    
    // Initialize Crashlytics
    await Firebase.initializeApp();
    
    // Capture Flutter errors
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
    
    // Capture async errors
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
    
    // Disable in debug mode
    await FirebaseCrashlytics.instance
        .setCrashlyticsCollectionEnabled(!kDebugMode);
    
    runApp(const ProviderScope(child: PdfProApp()));
  }, (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
  });
}
```

### 11.2 Custom Crash Context

```dart
// Add context to crash reports
class CrashReportingService {
  static void setUserContext({
    required bool isPremium,
    required String deviceTier, // low, medium, high
    required int totalFiles,
  }) {
    final crashlytics = FirebaseCrashlytics.instance;
    crashlytics.setCustomKey('is_premium', isPremium);
    crashlytics.setCustomKey('device_tier', deviceTier);
    crashlytics.setCustomKey('total_files', totalFiles);
    crashlytics.setCustomKey('app_version', AppConfig.version);
  }
  
  static void logBreadcrumb(String message) {
    FirebaseCrashlytics.instance.log(message);
  }
}
```

### 11.3 Play Console Vitals Monitoring

| **Metric** | **Threshold** | **Alert** |
|---|---|---|
| Crash rate | < 1.0% | 🔴 if > 1%, 🟡 if > 0.5% |
| ANR rate | < 0.5% | 🔴 if > 0.5%, 🟡 if > 0.2% |
| Excessive wakeups | < 10/hour | 🟡 if > 10 |
| Stuck partial wake locks | < 1/hour | 🟡 if > 1 |

---

## 12. DEPENDENCY MANAGEMENT

### 12.1 Update Strategy

| **Frequency** | **Action** | **Automated?** |
|---|---|---|
| Weekly | Run `flutter pub outdated` | Manual check |
| Monthly | Update minor/patch versions | Dependabot PR |
| Quarterly | Evaluate major version updates | Manual decision |
| On security advisory | Immediate patch update | Manual + hotfix |

### 12.2 Dependabot Configuration

```yaml
# .github/dependabot.yml
version: 2
updates:
  - package-ecosystem: "pub"
    directory: "/"
    schedule:
      interval: "monthly"
    labels:
      - "dependencies"
    open-pull-requests-limit: 5
    ignore:
      - dependency-name: "*"
        update-types: ["version-update:semver-major"]

  - package-ecosystem: "github-actions"
    directory: "/"
    schedule:
      interval: "monthly"
    labels:
      - "ci"
```

### 12.3 Dependency Lock File

```bash
# ALWAYS commit pubspec.lock
# This ensures reproducible builds across CI and local
git add pubspec.lock
git commit -m "chore(deps): update dependency lock file"
```

---

## 13. DEVOPS WORKFLOW DIAGRAMS

### 13.1 Complete CI/CD Pipeline Flow

```mermaid
graph TD
    subgraph Developer["👨‍💻 Developer"]
        CODE["Write Code"] --> COMMIT["git commit"]
        COMMIT --> PUSH["git push"]
    end

    subgraph CI["🔍 CI Pipeline (GitHub Actions)"]
        PUSH --> FORMAT["dart format<br/>--set-exit-if-changed"]
        PUSH --> ANALYZE["dart analyze<br/>--fatal-infos"]
        PUSH --> CODEGEN["build_runner<br/>check generated"]
        FORMAT & ANALYZE & CODEGEN --> TEST["flutter test<br/>--coverage"]
        TEST --> COVERAGE{"Coverage<br/>≥ 60%?"}
        COVERAGE -->|No| FAIL["❌ PR Blocked"]
        COVERAGE -->|Yes| BUILD["flutter build apk"]
        BUILD --> SIZE{"APK<br/>≤ 56MB?"}
        SIZE -->|No| WARN["⚠️ Size Warning"]
        SIZE -->|Yes| PASS["✅ CI Passed"]
        WARN --> PASS
    end

    subgraph Release["🚀 Release Pipeline"]
        TAG["git tag v1.x.x"] --> SIGN["Decode Keystore<br/>from secrets"]
        SIGN --> AAB["flutter build<br/>appbundle --release"]
        SIGN --> APK["flutter build apk<br/>--split-per-abi"]
        AAB --> GITHUB_REL["📦 GitHub Release<br/>Upload artifacts"]
        APK --> GITHUB_REL
        AAB --> FASTLANE["Fastlane: Upload<br/>to Internal Testing"]
    end

    subgraph Deployment["📱 Play Store Rollout"]
        FASTLANE --> INTERNAL["Internal Test<br/>(1 day)"]
        INTERNAL --> BETA["Closed Beta<br/>(3-5 days)"]
        BETA --> PROD_20["Production 20%<br/>(3-7 days)"]
        PROD_20 --> MONITOR{"Crash rate<br/>< 1%?"}
        MONITOR -->|Yes| PROD_100["Production 100%"]
        MONITOR -->|No| ROLLBACK["⏪ Rollback"]
    end

    PASS --> TAG

    style FAIL fill:#FFCDD2,stroke:#B71C1C
    style PASS fill:#C8E6C9,stroke:#2E7D32
    style PROD_100 fill:#C8E6C9,stroke:#2E7D32
    style ROLLBACK fill:#FFCDD2,stroke:#B71C1C
    style WARN fill:#FFF9C4,stroke:#F57F17
```

### 13.2 Release Decision Tree

```mermaid
graph TD
    READY["Code ready<br/>for release?"] --> TESTS{"All tests<br/>pass?"}
    TESTS -->|No| FIX["Fix failing tests"]
    FIX --> TESTS

    TESTS -->|Yes| CHECKLIST{"Pre-release<br/>checklist<br/>complete?"}
    CHECKLIST -->|No| COMPLETE["Complete checklist"]
    COMPLETE --> CHECKLIST

    CHECKLIST -->|Yes| TYPE{"Release type?"}

    TYPE -->|"Hotfix"| HOTFIX["Create hotfix/*<br/>branch from main"]
    HOTFIX --> HOTFIX_BUILD["Build + Tag<br/>v1.0.X"]
    HOTFIX_BUILD --> FAST_DEPLOY["Skip beta<br/>Deploy to 50%<br/>production"]

    TYPE -->|"Feature"| FEATURE["Merge develop<br/>→ release/*"]
    FEATURE --> BUMP["Bump version<br/>v1.X.0"]
    BUMP --> FULL_PIPELINE["Full pipeline:<br/>Internal → Beta<br/>→ 20% → 100%"]

    TYPE -->|"Major"| MAJOR["Merge develop<br/>→ release/*"]
    MAJOR --> MAJOR_BUMP["Bump version<br/>vX.0.0"]
    MAJOR_BUMP --> EXTENDED["Extended pipeline:<br/>Internal → Beta<br/>→ 10% → 25%<br/>→ 50% → 100%"]

    style FAST_DEPLOY fill:#FFF3E0,stroke:#E65100
    style FULL_PIPELINE fill:#E8F5E9,stroke:#2E7D32
    style EXTENDED fill:#E3F2FD,stroke:#1565C0
```

### 13.3 Secret Management Flow

```mermaid
graph TD
    subgraph LocalDev["🖥️ Local Development"]
        KP["key.properties<br/>(in .gitignore)"]
        JKS["upload-keystore.jks<br/>(in .gitignore)"]
    end

    subgraph GitHubSecrets["🔐 GitHub Secrets"]
        S1["KEYSTORE_BASE64"]
        S2["KEY_PROPERTIES"]
        S3["PLAY_STORE_JSON_KEY"]
    end

    subgraph CIPipeline["⚙️ CI Pipeline"]
        DECODE["Base64 decode<br/>keystore"]
        WRITE["Write<br/>key.properties"]
        SIGN_BUILD["Sign APK/AAB"]
    end

    subgraph Backup["💾 Secure Backup"]
        DRIVE["Google Drive<br/>(encrypted ZIP)"]
        USB["USB drive<br/>(physical backup)"]
    end

    KP --> S2
    JKS -->|"base64 encode"| S1
    S1 --> DECODE
    S2 --> WRITE
    DECODE & WRITE --> SIGN_BUILD

    JKS --> DRIVE & USB

    style GitHubSecrets fill:#E8EAF6,stroke:#283593
    style Backup fill:#FFF8E1,stroke:#F57F17
```

### 13.4 Monitoring & Alerting Flow

```mermaid
graph TD
    APP["App in Production"] --> CRASH["Crash occurs"]
    APP --> ANR["ANR occurs"]
    APP --> VITALS["Play Console<br/>collects vitals"]

    CRASH --> CRASHLYTICS["Firebase Crashlytics"]
    ANR --> PLAY_CONSOLE["Play Console<br/>Vitals"]
    VITALS --> PLAY_CONSOLE

    CRASHLYTICS --> ANALYZE_CRASH{"Crash rate<br/>> 1%?"}
    PLAY_CONSOLE --> ANALYZE_ANR{"ANR rate<br/>> 0.5%?"}

    ANALYZE_CRASH -->|Yes| HALT["🚨 HALT ROLLOUT"]
    ANALYZE_CRASH -->|No| MONITOR["Continue monitoring"]
    ANALYZE_ANR -->|Yes| HALT
    ANALYZE_ANR -->|No| MONITOR

    HALT --> DIAGNOSE["Read crash logs<br/>Identify root cause"]
    DIAGNOSE --> HOTFIX_BRANCH["Create hotfix/*"]
    HOTFIX_BRANCH --> FIX_DEPLOY["Fix → Test → Deploy"]
    FIX_DEPLOY --> RESUME["Resume rollout"]

    style HALT fill:#FFCDD2,stroke:#B71C1C
    style MONITOR fill:#C8E6C9,stroke:#2E7D32
```
