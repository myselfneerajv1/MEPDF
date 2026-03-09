# 💰 PDF PRO Editor – Monetization & In-App Purchase Specification
## Complete Revenue Architecture – Extended Edition

**Version:** 7.1.0 | **Last Updated:** March 2026  
**Context:** Offline-first Flutter app | Google Play Billing 6.0+ | AdMob  
**Source:** Synthesized from enhanced PRD (monetization), TAD (architecture), database schema, state management, and error handling

---

## 📋 TABLE OF CONTENTS
1. [Monetization Strategy](#1-monetization-strategy)
2. [Free vs Premium Feature Matrix](#2-free-vs-premium-feature-matrix)
3. [Daily Limit System](#3-daily-limit-system)
4. [Ad Architecture](#4-ad-architecture)
5. [Google Play Billing Integration](#5-google-play-billing-integration)
6. [Subscription Products](#6-subscription-products)
7. [Paywall UI & Conversion Funnel](#7-paywall-ui--conversion-funnel)
8. [Receipt Validation & Security](#8-receipt-validation--security)
9. [Premium State Management](#9-premium-state-management)
10. [Revenue Analytics & KPIs](#10-revenue-analytics--kpis)
11. [Edge Cases & Error Handling](#11-edge-cases--error-handling)
12. [Monetization Workflow Diagrams](#12-monetization-workflow-diagrams)

---

## 1. MONETIZATION STRATEGY

### 1.1 Revenue Model

| **Stream** | **Contribution (est.)** | **Implementation** |
|---|---|---|
| Interstitial ads | 50-60% | Between tool operations |
| Banner ads | 15-20% | Home screen footer |
| Rewarded video ads | 10-15% | Watch ad → +1 operation |
| Premium subscriptions | 15-25% | Monthly / Yearly / Lifetime |

### 1.2 Core Philosophy

| **Principle** | **Rule** | **Rationale** |
|---|---|---|
| **Never paywall core reading** | PDF open + read is always free | Users must trust the app before paying |
| **Generous free tier** | 3-5 daily operations per tool | Users experience value before hitting limits |
| **Ads respect UX** | No ads during editing, never mid-operation | Interrupting work = instant uninstall |
| **Premium = remove friction** | Premium removes ads + limits, doesn't add features | All features available to free users |
| **No dark patterns** | Clear pricing, easy cancellation, no hidden fees | Google Play policy compliance + user trust |
| **India-first pricing** | ₹ pricing optimized for Indian market | 60%+ target market |

---

## 2. FREE VS PREMIUM FEATURE MATRIX

### 2.1 Complete Feature Access Table

| **Feature** | **Free** | **Premium** | **Limit Type** |
|---|---|---|---|
| **PDF Reader** | ✅ Unlimited | ✅ Unlimited | — |
| **Bookmarks** | ✅ Unlimited | ✅ Unlimited | — |
| **Text Search** | ✅ Unlimited | ✅ Unlimited | — |
| **Night/Sepia Mode** | ✅ Unlimited | ✅ Unlimited | — |
| **File Browser** | ✅ Unlimited | ✅ Unlimited | — |
| **Favorites** | ✅ Unlimited | ✅ Unlimited | — |
| **PDF Merge** | ⚠️ 3/day | ✅ Unlimited | Daily counter |
| **PDF Split** | ⚠️ 3/day | ✅ Unlimited | Daily counter |
| **PDF Compress** | ⚠️ 5/day | ✅ Unlimited | Daily counter |
| **Image → PDF** | ⚠️ 3/day | ✅ Unlimited | Daily counter |
| **PDF → Image** | ⚠️ 3/day | ✅ Unlimited | Daily counter |
| **OCR** | ⚠️ 3/day | ✅ Unlimited | Daily counter |
| **Add/Remove Password** | ⚠️ 3/day | ✅ Unlimited | Daily counter |
| **Watermark** | ⚠️ 2/day | ✅ Unlimited | Daily counter |
| **Annotations** | ✅ Unlimited | ✅ Unlimited | — |
| **Signatures** | ✅ Save 2 max | ✅ Save 10 max | Count limit |
| **Batch Processing** | ❌ Not available | ✅ Available | Feature gate |
| **Banner Ads** | 📢 Shown | ❌ Hidden | — |
| **Interstitial Ads** | 📢 Every 3rd tool use | ❌ Hidden | Counter |
| **Rewarded Ads** | ✅ Watch for +1 op | N/A | — |

### 2.2 Free Tier Limits (Daily Reset at Midnight Local Time)

| **Operation** | **Free Daily Limit** | **Rewarded Ad Bonus** | **Premium** |
|---|---|---|---|
| `merge` | 3 | +1 per ad (max 3 bonus) | ∞ |
| `split` | 3 | +1 per ad (max 3 bonus) | ∞ |
| `compress` | 5 | +1 per ad (max 3 bonus) | ∞ |
| `image_to_pdf` | 3 | +1 per ad (max 3 bonus) | ∞ |
| `pdf_to_image` | 3 | +1 per ad (max 3 bonus) | ∞ |
| `ocr` | 3 | +1 per ad (max 3 bonus) | ∞ |
| `encrypt` | 3 | +1 per ad (max 3 bonus) | ∞ |
| `watermark` | 2 | +1 per ad (max 2 bonus) | ∞ |

---

## 3. DAILY LIMIT SYSTEM

### 3.1 Limit Checking Flow

```dart
class DailyLimitService {
  final OperationHistoryDao _opDao;
  final HiveService _hive;
  final PremiumStateProvider _premium;

  /// Check if user can perform operation
  Future<LimitCheckResult> canPerform(String operation) async {
    // 1. Premium bypasses all limits
    final isPremium = await _premium.isActive();
    if (isPremium) return LimitCheckResult.allowed();

    // 2. Check today's usage
    final todayCount = await _opDao.getTodayCount(operation);
    final baseLimit = DailyLimitsBox.freeLimits[operation] ?? 3;
    
    // 3. Check rewarded ad bonus
    final bonusKey = DailyLimitsBox.key('${operation}_bonus', DateTime.now());
    final bonusCount = _hive.getInt(bonusKey) ?? 0;
    
    final totalLimit = baseLimit + bonusCount;

    if (todayCount < totalLimit) {
      return LimitCheckResult.allowed(
        remaining: totalLimit - todayCount - 1,
        total: totalLimit,
      );
    }

    // 4. Check if rewarded ad is available
    final maxBonus = operation == 'watermark' ? 2 : 3;
    final canWatchAd = bonusCount < maxBonus;

    return LimitCheckResult.blocked(
      used: todayCount,
      limit: totalLimit,
      canWatchAd: canWatchAd,
    );
  }

  /// Grant bonus operation after watching rewarded ad
  Future<void> grantAdBonus(String operation) async {
    final bonusKey = DailyLimitsBox.key('${operation}_bonus', DateTime.now());
    final current = _hive.getInt(bonusKey) ?? 0;
    await _hive.setInt(bonusKey, current + 1);
  }
}

@freezed
class LimitCheckResult with _$LimitCheckResult {
  const factory LimitCheckResult.allowed({
    @Default(999) int remaining,
    @Default(999) int total,
  }) = _Allowed;
  const factory LimitCheckResult.blocked({
    required int used,
    required int limit,
    required bool canWatchAd,
  }) = _Blocked;
}
```

### 3.2 Midnight Reset Mechanism

```dart
/// Daily limits reset automatically because:
/// 1. DailyLimitsBox keys include date: 'merge_2026-03-09'
/// 2. At midnight, queries for the new date return 0
/// 3. Old keys are cleaned up weekly via HiveService.cleanupOldLimits()

class HiveService {
  static Future<void> cleanupOldLimits() async {
    final box = Hive.box(DailyLimitsBox.boxName);
    final cutoff = DateTime.now().subtract(const Duration(days: 7));
    final cutoffStr = cutoff.toIso8601String().substring(0, 10);
    
    final keysToDelete = box.keys.where((key) {
      final parts = key.toString().split('_');
      final dateStr = parts.last;
      return dateStr.compareTo(cutoffStr) < 0;
    }).toList();
    
    await box.deleteAll(keysToDelete);
  }
}
```

---

## 4. AD ARCHITECTURE

### 4.1 Ad Placement Map

| **Placement** | **Ad Type** | **When Shown** | **Frequency** | **Screen** |
|---|---|---|---|---|
| Home footer | Banner (320×50) | Always visible (free users) | Persistent | Home |
| File browser footer | Banner (320×50) | While browsing | Persistent | File Browser |
| Post-tool completion | Interstitial | After every 3rd tool operation | Counter-based | Result screen |
| Daily limit reached | Rewarded Video | User opts in ("+1 operation") | On demand | Limit dialog |
| PDF close | Interstitial | After closing 5th PDF in session | Counter-based | Transition |
| Settings | None | Never | — | Settings |
| PDF Viewer | None | Never while reading | — | Viewer |
| PDF Editor | None | Never while editing | — | Editor |

### 4.2 Ad Service Implementation

```dart
class AdService {
  static late BannerAd _homeBanner;
  static InterstitialAd? _interstitial;
  static RewardedAd? _rewardedAd;
  static int _toolUseCounter = 0;
  static int _pdfCloseCounter = 0;

  static Future<void> initialize() async {
    await MobileAds.instance.initialize();
    
    // Pre-load ads
    _loadHomeBanner();
    _loadInterstitial();
    _preloadRewarded();
  }

  // ── Banner ──
  static void _loadHomeBanner() {
    _homeBanner = BannerAd(
      adUnitId: _AdIds.banner,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          // Retry after 60 seconds
          Future.delayed(const Duration(seconds: 60), _loadHomeBanner);
        },
      ),
    )..load();
  }

  // ── Interstitial ──
  static void _loadInterstitial() {
    InterstitialAd.load(
      adUnitId: _AdIds.interstitial,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitial = ad,
        onAdFailedToLoad: (error) {
          _interstitial = null;
          // Retry after 30 seconds
          Future.delayed(const Duration(seconds: 30), _loadInterstitial);
        },
      ),
    );
  }

  /// Show interstitial after tool use (every 3rd use)
  static Future<bool> showPostToolInterstitial() async {
    _toolUseCounter++;
    if (_toolUseCounter % 3 != 0) return false;
    if (_interstitial == null) return false;

    _interstitial!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _loadInterstitial(); // Preload next
      },
    );

    await _interstitial!.show();
    _interstitial = null;
    return true;
  }

  // ── Rewarded ──
  static void _preloadRewarded() {
    RewardedAd.load(
      adUnitId: _AdIds.rewarded,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) => _rewardedAd = ad,
        onAdFailedToLoad: (error) {
          _rewardedAd = null;
          Future.delayed(const Duration(seconds: 30), _preloadRewarded);
        },
      ),
    );
  }

  /// Show rewarded ad for +1 daily operation
  static Future<bool> showRewardedAd() async {
    if (_rewardedAd == null) return false;

    final completer = Completer<bool>();

    _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _preloadRewarded();
        if (!completer.isCompleted) completer.complete(false);
      },
    );

    await _rewardedAd!.show(
      onUserEarnedReward: (ad, reward) {
        if (!completer.isCompleted) completer.complete(true);
      },
    );

    _rewardedAd = null;
    return completer.future;
  }

  static bool get isRewardedReady => _rewardedAd != null;
}

class _AdIds {
  // Use test IDs in debug, real IDs in release
  static String get banner => kDebugMode
      ? 'ca-app-pub-3940256099942544/6300978111'
      : 'ca-app-pub-XXXX/YYYY'; // Replace with real ID
  static String get interstitial => kDebugMode
      ? 'ca-app-pub-3940256099942544/1033173712'
      : 'ca-app-pub-XXXX/YYYY';
  static String get rewarded => kDebugMode
      ? 'ca-app-pub-3940256099942544/5224354917'
      : 'ca-app-pub-XXXX/YYYY';
}
```

### 4.3 Ad UX Rules

| **Rule** | **Implementation** | **Why** |
|---|---|---|
| No ads during PDF viewing | Ad widgets hidden in viewer | Users will uninstall if reading is interrupted |
| No ads during editing | Ad widgets hidden in editor | Creative flow must not be broken |
| No ads during operations | Interstitial AFTER completion, never during | Mid-operation ads cause rage |
| 3s minimum delay before interstitial | Show loading first, then ad | Abrupt ads feel aggressive |
| Respect "no personalized ads" | `AdRequest(nonPersonalizedAds: true)` if consent denied | GDPR / Play Store policy |
| Test ads in debug | Use Google test ad unit IDs | Avoid policy violations |
| Battery-conscious refresh | Banner refresh 60s → 120s on low battery | Battery preservation |

---

## 5. GOOGLE PLAY BILLING INTEGRATION

### 5.1 Dependencies

```yaml
dependencies:
  in_app_purchase: ^3.2.0
  # Or for more control:
  # in_app_purchase_android: ^0.3.0
```

### 5.2 Billing Service

```dart
class BillingService {
  final InAppPurchase _iap = InAppPurchase.instance;
  late StreamSubscription<List<PurchaseDetails>> _subscription;

  Future<void> initialize() async {
    final available = await _iap.isAvailable();
    if (!available) {
      AppLogger.warning('In-app purchases not available');
      return;
    }

    // Listen for purchase updates
    _subscription = _iap.purchaseStream.listen(
      _onPurchaseUpdate,
      onError: (error) => AppLogger.error('BillingService', error),
    );
  }

  /// Fetch available products from Play Console
  Future<Result<List<ProductDetails>>> getProducts() async {
    try {
      final ids = {
        ProductIds.monthlySubscription,
        ProductIds.yearlySubscription,
        ProductIds.lifetimeOneTime,
      };

      final response = await _iap.queryProductDetails(ids);

      if (response.notFoundIDs.isNotEmpty) {
        AppLogger.warning('Products not found: ${response.notFoundIDs}');
      }

      if (response.productDetails.isEmpty) {
        return Result.failure(const PurchaseFailure(
          reason: 'No products available',
        ));
      }

      return Result.success(response.productDetails);
    } catch (e, stack) {
      AppLogger.error('BillingService.getProducts', e, stack);
      return Result.failure(const PurchaseFailure());
    }
  }

  /// Initiate a purchase
  Future<Result<void>> purchase(ProductDetails product) async {
    try {
      final param = PurchaseParam(productDetails: product);

      if (product.id == ProductIds.lifetimeOneTime) {
        await _iap.buyNonConsumable(purchaseParam: param);
      } else {
        await _iap.buyNonConsumable(purchaseParam: param);
      }

      return const Result.success(null);
    } catch (e, stack) {
      AppLogger.error('BillingService.purchase', e, stack);
      return Result.failure(const PurchaseFailure());
    }
  }

  /// Restore previous purchases
  Future<void> restorePurchases() async {
    await _iap.restorePurchases();
  }

  /// Handle purchase updates from Play Store
  void _onPurchaseUpdate(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      switch (purchase.status) {
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          await _verifyAndDeliver(purchase);
          break;
        case PurchaseStatus.error:
          AppLogger.error('Purchase error', purchase.error);
          break;
        case PurchaseStatus.canceled:
          AppLogger.info('Purchase cancelled');
          break;
        case PurchaseStatus.pending:
          AppLogger.info('Purchase pending');
          break;
      }

      // Complete pending purchases (required by Play Store)
      if (purchase.pendingCompletePurchase) {
        await _iap.completePurchase(purchase);
      }
    }
  }

  Future<void> _verifyAndDeliver(PurchaseDetails purchase) async {
    // Verify purchase token (see Section 8)
    final isValid = await _verifyPurchase(purchase);

    if (isValid) {
      // Save to database
      await _savePremiumState(purchase);
      // Update cached premium status
      // (Provider will be invalidated)
    }
  }

  void dispose() {
    _subscription.cancel();
  }
}

class ProductIds {
  static const String monthlySubscription = 'pdf_pro_monthly';
  static const String yearlySubscription = 'pdf_pro_yearly';
  static const String lifetimeOneTime = 'pdf_pro_lifetime';
}
```

---

## 6. SUBSCRIPTION PRODUCTS

### 6.1 Product Configuration (Play Console)

| **Product** | **ID** | **Type** | **Price (India)** | **Price (US)** | **Billing Period** |
|---|---|---|---|---|---|
| PDF Pro Monthly | `pdf_pro_monthly` | Subscription | ₹79/mo | $0.99/mo | Monthly, auto-renew |
| PDF Pro Yearly | `pdf_pro_yearly` | Subscription | ₹499/yr | $5.99/yr | Yearly, auto-renew |
| PDF Pro Lifetime | `pdf_pro_lifetime` | One-time | ₹999 | $11.99 | Forever |

### 6.2 Pricing Strategy

| **Decision** | **Rationale** |
|---|---|
| Yearly = ~47% cheaper than 12× monthly | Encourages long-term commitment |
| Lifetime = ~1.7× yearly price | Attracts power users, one-time revenue |
| India pricing in ₹ | Localized pricing per Play Console regions |
| Free trial: 3 days (monthly), 7 days (yearly) | Let users experience premium before charging |
| Grace period: 7 days | Retain users during payment failures |

### 6.3 Trial & Grace Period Rules

| **Scenario** | **Duration** | **Access** | **After Expiry** |
|---|---|---|---|
| Monthly free trial | 3 days | Full premium | Auto-converts to paid or reverts to free |
| Yearly free trial | 7 days | Full premium | Auto-converts to paid or reverts to free |
| Grace period (payment failed) | 7 days | Full premium | Subscription suspended until payment resolves |
| Account hold | 30 days | Free tier | Subscription retains, resumes on payment |

---

## 7. PAYWALL UI & CONVERSION FUNNEL

### 7.1 Paywall Trigger Points

| **Trigger** | **Context** | **CTA Emphasis** |
|---|---|---|
| Daily limit reached | Tool usage gate | "Watch Ad" primary, "Go Premium" secondary |
| 5th tool use in session | Soft prompt (dismissible) | "Remove ads & limits" banner |
| After 7 days of active use | Smart timing upsell | Full paywall with benefits list |
| Settings → Premium | User-initiated | Full product comparison |
| Batch processing attempted | Feature gate | "Premium feature" with explanation |

### 7.2 Paywall Screen Design

```dart
class PaywallScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(productsProvider);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header with illustration
            _PremiumHeader(),
            
            // Benefits list
            _BenefitsList(benefits: [
              _Benefit(Icons.block, l10n.premium_feature_noAds),
              _Benefit(Icons.all_inclusive, l10n.premium_feature_unlimitedTools),
              _Benefit(Icons.layers, l10n.premium_feature_batchProcessing),
            ]),
            
            // Product cards
            products.when(
              data: (prods) => _ProductCards(products: prods),
              loading: () => const CircularProgressIndicator(),
              error: (_, __) => _FallbackPricing(),
            ),
            
            // Restore purchases link
            TextButton(
              onPressed: () => ref.read(billingServiceProvider).restorePurchases(),
              child: Text(l10n.premium_restore),
            ),
            
            // Legal text
            _LegalDisclaimer(),
          ],
        ),
      ),
    );
  }
}
```

### 7.3 Conversion Funnel Metrics

| **Stage** | **Metric** | **Target** |
|---|---|---|
| Impressions | Paywall shown | Track locally |
| Engagement | User scrolls/interacts | > 50% |
| CTA tap | "Subscribe" tapped | > 15% |
| Purchase initiated | Play Store dialog shown | > 10% |
| Purchase completed | Payment successful | > 5% |
| Trial → Paid | Trial converts after expiry | > 30% |

---

## 8. RECEIPT VALIDATION & SECURITY

### 8.1 Client-Side Verification (MVP)

```dart
/// For MVP (no backend): client-side verification only
/// This is sufficient for a solo-dev app with low fraud risk
class PurchaseVerifier {
  /// Basic client-side validation
  Future<bool> verify(PurchaseDetails purchase) async {
    // 1. Check purchase status
    if (purchase.status != PurchaseStatus.purchased &&
        purchase.status != PurchaseStatus.restored) {
      return false;
    }

    // 2. Verify product ID is one of ours
    final validIds = {
      ProductIds.monthlySubscription,
      ProductIds.yearlySubscription,
      ProductIds.lifetimeOneTime,
    };
    if (!validIds.contains(purchase.productID)) {
      AppLogger.warning('Unknown product: ${purchase.productID}');
      return false;
    }

    // 3. Check purchase token is not empty
    if (purchase.verificationData.serverVerificationData.isEmpty) {
      return false;
    }

    // 4. For subscriptions, check not expired
    // (Play Billing library handles this automatically)

    return true;
  }
}
```

> [!IMPORTANT]
> **Client-side only verification is acceptable for MVP** because:
> - App is offline-first (no backend)
> - Premium removes ads/limits but doesn't unlock exclusive features
> - Revenue loss from piracy is lower risk than engineering a backend
> - Post-revenue, add server-side verification via Cloud Functions

### 8.2 Future: Server-Side Verification (Post-Revenue)

```
POST /api/verify-purchase
{
  "purchaseToken": "...",
  "productId": "pdf_pro_yearly",
  "packageName": "com.pdfpro.editor"
}

Response:
{
  "valid": true,
  "expiryTime": "2027-03-09T00:00:00Z",
  "autoRenewing": true
}
```

---

## 9. PREMIUM STATE MANAGEMENT

### 9.1 Premium Provider

```dart
@Riverpod(keepAlive: true)
class PremiumState extends _$PremiumState {
  @override
  FutureOr<PremiumStatus> build() async {
    // 1. Quick check from Hive (instant)
    final cached = ref.read(settingsServiceProvider).getBool('is_premium') ?? false;
    
    // 2. Verify from database (source of truth)
    final dao = ref.read(premiumStateDaoProvider);
    final dbState = await dao.getCurrent();
    
    if (dbState == null) {
      return PremiumStatus(
        isActive: false,
        type: SubscriptionType.none,
        dailyUsage: await _getTodayUsage(),
        dailyLimits: DailyLimitsBox.freeLimits.map((k, v) => MapEntry(k, v)),
      );
    }

    // 3. Check expiry
    final isActive = dbState.isActive &&
        (dbState.expiresAt == null || dbState.expiresAt!.isAfter(DateTime.now()));

    // 4. Update Hive cache
    await ref.read(settingsServiceProvider).setBool('is_premium', isActive);

    return PremiumStatus(
      isActive: isActive,
      type: _mapType(dbState.subscriptionType),
      expiresAt: dbState.expiresAt,
      dailyUsage: isActive ? {} : await _getTodayUsage(),
      dailyLimits: DailyLimitsBox.freeLimits.map((k, v) => MapEntry(k, v)),
    );
  }

  Future<void> onPurchaseVerified(PurchaseDetails purchase) async {
    final dao = ref.read(premiumStateDaoProvider);

    await dao.updateState(PremiumStateCompanion(
      subscriptionType: Value(purchase.productID.contains('monthly') ? 'monthly'
          : purchase.productID.contains('yearly') ? 'yearly' : 'lifetime'),
      purchaseToken: Value(purchase.verificationData.serverVerificationData),
      productId: Value(purchase.productID),
      purchasedAt: Value(DateTime.now()),
      expiresAt: Value(_calculateExpiry(purchase.productID)),
      isActive: const Value(true),
      lastVerifiedAt: Value(DateTime.now()),
    ));

    // Refresh state
    ref.invalidateSelf();
    
    // Update cache
    await ref.read(settingsServiceProvider).setBool('is_premium', true);
  }

  Future<void> onSubscriptionExpired() async {
    final dao = ref.read(premiumStateDaoProvider);
    await dao.deactivate();
    ref.invalidateSelf();
    await ref.read(settingsServiceProvider).setBool('is_premium', false);
  }

  Future<Map<String, int>> _getTodayUsage() async {
    final dao = ref.read(operationHistoryDaoProvider);
    final usage = <String, int>{};
    for (final op in DailyLimitsBox.freeLimits.keys) {
      usage[op] = await dao.getTodayCount(op);
    }
    return usage;
  }

  DateTime? _calculateExpiry(String productId) {
    if (productId.contains('lifetime')) return null;
    if (productId.contains('yearly')) return DateTime.now().add(const Duration(days: 365));
    return DateTime.now().add(const Duration(days: 30));
  }
}
```

### 9.2 Premium Gate Widget

```dart
/// Wraps any tool action with premium/limit checking
class PremiumGate extends ConsumerWidget {
  final String operation;
  final VoidCallback onAllowed;
  final Widget child;

  const PremiumGate({
    required this.operation,
    required this.onAllowed,
    required this.child,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () async {
        final premium = await ref.read(premiumStateProvider.future);
        
        if (premium.canPerform(operation)) {
          onAllowed();
          return;
        }

        // Show limit dialog
        if (context.mounted) {
          _showLimitDialog(context, ref, premium);
        }
      },
      child: child,
    );
  }

  void _showLimitDialog(BuildContext context, WidgetRef ref, PremiumStatus premium) {
    final l10n = AppLocalizations.of(context);
    
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.premium_dailyLimit(
            used: premium.dailyUsage[operation] ?? 0,
            max: premium.dailyLimits[operation] ?? 3,
          )),
          
          if (AdService.isRewardedReady) ...[
            ElevatedButton.icon(
              onPressed: () async {
                final rewarded = await AdService.showRewardedAd();
                if (rewarded) {
                  await ref.read(dailyLimitServiceProvider)
                      .grantAdBonus(operation);
                  ref.invalidate(premiumStateProvider);
                  if (ctx.mounted) Navigator.pop(ctx);
                  onAllowed();
                }
              },
              icon: const Icon(Icons.play_circle),
              label: Text(l10n.premium_watchAd),
            ),
          ],
          
          OutlinedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.push(ctx, MaterialPageRoute(
                builder: (_) => const PaywallScreen(),
              ));
            },
            child: Text(l10n.premium_title),
          ),
        ],
      ),
    );
  }
}
```

---

## 10. REVENUE ANALYTICS & KPIs

### 10.1 Key Metrics (Tracked Locally)

| **Metric** | **How Tracked** | **Storage** |
|---|---|---|
| Tool usage per day | `operation_history` table | Drift DB |
| Limit hits per day | Counter when gate blocks | Hive KV |
| Ad impressions | AdMob SDK (automatic) | AdMob dashboard |
| Rewarded ads completed | Counter on reward callback | Hive KV |
| Paywall impressions | Counter on paywall open | Hive KV |
| Conversion rate | Premium purchases / paywall views | Local calculation |
| Subscription start/end | `premium_state` table | Drift DB |

### 10.2 Revenue Targets (India Market)

| **KPI** | **Month 1** | **Month 3** | **Month 6** | **Month 12** |
|---|---|---|---|---|
| DAU | 500 | 2,000 | 8,000 | 25,000 |
| Free → Premium | 1% | 2% | 3% | 4% |
| ARPU (ads) | ₹0.5/day | ₹0.8/day | ₹1.0/day | ₹1.2/day |
| ARPU (premium) | ₹79/mo | ₹79/mo | ₹79/mo | ₹79/mo |
| Monthly Revenue | ₹8K | ₹50K | ₹3L | ₹12L |

---

## 11. EDGE CASES & ERROR HANDLING

### 11.1 Purchase Error Scenarios

| **Scenario** | **User Action** | **App Response** |
|---|---|---|
| Play Store unavailable | Tap subscribe | Show error: "Play Store unavailable. Check your connection." |
| Purchase cancelled by user | Cancel in Play dialog | Log, no state change, dismissible |
| Payment declined | Card fails | Show error from Play Store (automatic) |
| Duplicate purchase | Already subscribed | Show "Already subscribed" toast |
| Restore finds nothing | Tap restore | Show "No previous purchases found" |
| Subscription expired | Open app | Graceful downgrade to free tier, show banner |
| Pending purchase (slow payment) | Alternative payment methods | Show "Purchase pending" state, check on next launch |
| Refund processed | Google processes refund | Revoke premium on next verification check |
| Network error during purchase | Internet drops | Play Store handles retry |
| App killed during purchase | Force close | `pendingCompletePurchase` handled on next launch |

### 11.2 Error Mapping

```dart
class PurchaseFailure extends AppFailure {
  final String reason;
  const PurchaseFailure({this.reason = 'Purchase could not be completed'});

  @override
  String get code => 'PURCHASE_FAILED';
  @override
  bool get isRecoverable => true;
  @override
  String getMessage(AppLocalizations l10n) => l10n.error_purchaseFailed;
}

class SubscriptionExpiredFailure extends AppFailure {
  @override
  String get code => 'SUBSCRIPTION_EXPIRED';
  @override
  bool get isRecoverable => true;
  @override
  String getMessage(AppLocalizations l10n) =>
    'Your premium subscription has expired. Renew to continue.';
}
```

---

## 12. MONETIZATION WORKFLOW DIAGRAMS

### 12.1 Complete Premium Gate Flow

```mermaid
graph TD
    USER["User taps<br/>tool button"] --> PREMIUM{"Is<br/>Premium?"}
    
    PREMIUM -->|Yes| EXECUTE["✅ Execute<br/>operation"]
    PREMIUM -->|No| LIMIT{"Daily limit<br/>remaining?"}
    
    LIMIT -->|"Yes (2/3 used)"| EXECUTE
    LIMIT -->|"No (3/3 used)"| DIALOG["Show limit<br/>dialog"]
    
    DIALOG --> WATCH{"Watch<br/>rewarded ad?"}
    WATCH -->|Yes| AD["Show rewarded<br/>video ad"]
    AD -->|Complete| BONUS["+1 daily bonus"]
    BONUS --> EXECUTE
    AD -->|Fail/Skip| PAYWALL["Show premium<br/>paywall"]
    
    WATCH -->|No| PAYWALL
    
    PAYWALL --> PURCHASE{"User<br/>subscribes?"}
    PURCHASE -->|Yes| VERIFY["Verify purchase<br/>token"]
    VERIFY --> ACTIVATE["Activate premium<br/>in DB + Hive"]
    ACTIVATE --> EXECUTE
    PURCHASE -->|No| DISMISS["User dismisses<br/>(can try tomorrow)"]
    
    EXECUTE --> LOG["Log to<br/>operation_history"]
    EXECUTE --> COUNTER{"Every 3rd<br/>tool use?"}
    COUNTER -->|Yes| INTERSTITIAL["Show interstitial<br/>ad (free users)"]
    COUNTER -->|No| DONE["✅ Done"]
    INTERSTITIAL --> DONE
    
    style EXECUTE fill:#C8E6C9,stroke:#2E7D32
    style DISMISS fill:#FFF9C4,stroke:#F57F17
```

### 12.2 Ad Lifecycle

```mermaid
graph TD
    subgraph Banner["📢 Banner Ad"]
        B_INIT["App launch"] --> B_LOAD["Load banner"]
        B_LOAD -->|Success| B_SHOW["Show on Home<br/>+ File Browser"]
        B_LOAD -->|Fail| B_RETRY["Retry in 60s"]
        B_RETRY --> B_LOAD
        B_SHOW --> B_PREMIUM{"User goes<br/>premium?"}
        B_PREMIUM -->|Yes| B_HIDE["Hide + dispose"]
    end

    subgraph Interstitial["📺 Interstitial"]
        I_PRELOAD["Preload on<br/>app start"] --> I_READY["Ad ready"]
        I_READY --> I_TRIGGER["3rd tool use<br/>OR 5th PDF close"]
        I_TRIGGER --> I_SHOW["Show ad"]
        I_SHOW --> I_DISMISS["User closes"]
        I_DISMISS --> I_PRELOAD
    end

    subgraph Rewarded["🎁 Rewarded"]
        R_PRELOAD["Preload on<br/>limit hit"] --> R_READY["Ad ready"]
        R_READY --> R_OFFER["Offer: '+1 operation'"]
        R_OFFER --> R_WATCH["User watches<br/>full video"]
        R_WATCH --> R_REWARD["+1 daily bonus<br/>save to Hive"]
        R_REWARD --> R_PRELOAD
    end

    style B_SHOW fill:#FFF9C4,stroke:#F57F17
    style I_SHOW fill:#FFF9C4,stroke:#F57F17
    style R_REWARD fill:#C8E6C9,stroke:#2E7D32
```

### 12.3 Subscription State Machine

```mermaid
stateDiagram-v2
    [*] --> Free
    
    Free --> TrialActive : startTrial()
    Free --> PremiumActive : purchase()
    
    TrialActive --> PremiumActive : trialConverts()
    TrialActive --> Free : trialExpires()
    
    PremiumActive --> GracePeriod : paymentFails()
    PremiumActive --> Free : cancelAndExpires()
    PremiumActive --> PremiumActive : autoRenews()
    
    GracePeriod --> PremiumActive : paymentResolved()
    GracePeriod --> AccountHold : gracePeriodExpires()
    
    AccountHold --> PremiumActive : paymentResolved()
    AccountHold --> Free : holdExpires(30d)
    
    Free --> PremiumActive : restorePurchases()
    
    note right of Free
      Daily limits active
      Ads shown
    end note
    
    note right of PremiumActive
      No limits
      No ads
    end note
```

### 12.4 Revenue Flow

```mermaid
graph LR
    subgraph Users["👥 Users"]
        FREE["Free Users<br/>(96%)"]
        PREMIUM["Premium Users<br/>(4%)"]
    end

    subgraph Revenue["💰 Revenue"]
        ADS["Ad Revenue<br/>₹0.8/DAU/day"]
        SUBS["Subscription<br/>₹79-499/user"]
    end

    subgraph Metrics["📊 Metrics"]
        ARPU["ARPU<br/>₹1.5/DAU/day"]
        MRR["Monthly Revenue<br/>₹3L at 8K DAU"]
    end

    FREE -->|"Banner + Interstitial"| ADS
    FREE -->|"Rewarded ads"| ADS
    FREE -->|"2-4% convert"| PREMIUM
    PREMIUM -->|"₹79/mo or ₹499/yr"| SUBS

    ADS --> ARPU
    SUBS --> ARPU
    ARPU --> MRR

    style FREE fill:#E3F2FD,stroke:#1565C0
    style PREMIUM fill:#C8E6C9,stroke:#2E7D32
    style MRR fill:#FFF9C4,stroke:#F57F17
```
