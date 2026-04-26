import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:rivala/core/analytics/analytics_events.dart';
import 'package:rivala/core/analytics/analytics_service.dart';
import 'package:rivala/core/models/iap_exception.dart';
import 'package:rivala/features/store/data/iap_repository.dart';

/// Outcome of a single purchase attempt, broadcast to any listening overlay.
enum IapPurchaseStatus {
  idle,
  starting,
  pending,
  verifying,
  success,
  cancelled,
  error,
}

/// Emitted for every state change in the purchase lifecycle.
class IapPurchaseUpdate {
  const IapPurchaseUpdate(
    this.status, {
    this.sku,
    this.coinsCredited,
    this.balanceAfter,
    this.error,
  });

  final IapPurchaseStatus status;
  final String? sku;
  final int? coinsCredited;
  final int? balanceAfter;
  final IapException? error;
}

/// Singleton-like service (one per Riverpod graph) that owns the
/// [InAppPurchase] stream and drives the verify-receipt Edge Function.
///
/// Call [initialize] once from the app shell's post-frame callback. The
/// guard (`_initialized`) makes it safe to call repeatedly.
class IapService {
  IapService(this._ref);

  final Ref _ref;
  final InAppPurchase _iap = InAppPurchase.instance;

  StreamSubscription<List<PurchaseDetails>>? _subscription;
  final StreamController<IapPurchaseUpdate> _updates =
      StreamController<IapPurchaseUpdate>.broadcast();

  bool _initialized = false;
  bool _storeAvailable = false;

  /// True once the plugin reported store availability.
  bool get isAvailable => _storeAvailable;

  /// Broadcast of every purchase lifecycle transition.
  Stream<IapPurchaseUpdate> get updates => _updates.stream;

  /// Idempotent. Subscribes to [InAppPurchase.purchaseStream] and checks
  /// store availability. Safe to call from app start even when signed out.
  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    if (!_isSupportedPlatform) {
      _storeAvailable = false;
      return;
    }

    try {
      _storeAvailable = await _iap.isAvailable();
    } on Object catch (e) {
      _storeAvailable = false;
      debugPrint('IAP: isAvailable threw: $e');
    }

    _subscription ??= _iap.purchaseStream.listen(
      _onPurchaseUpdate,
      onDone: () => _subscription?.cancel(),
      onError: (Object e) {
        debugPrint('IAP: purchaseStream error: $e');
      },
    );
  }

  /// Launch a consumable purchase flow. Returns once the OS sheet is shown;
  /// result is delivered via [updates].
  Future<void> buyConsumable(ProductDetails product) async {
    if (!_storeAvailable) {
      _emit(
        IapPurchaseUpdate(
          IapPurchaseStatus.error,
          sku: product.id,
          error: const IapException.client(IapErrorCode.storeUnreachable),
        ),
      );
      return;
    }

    _emit(IapPurchaseUpdate(IapPurchaseStatus.starting, sku: product.id));
    _ref
        .read(analyticsServiceProvider)
        .track(AnalyticsEvents.iapCheckoutOpened, props: {'sku': product.id});

    final param = PurchaseParam(productDetails: product);
    try {
      final accepted = await _iap.buyConsumable(
        purchaseParam: param,
        autoConsume: false, // we consume only after server credit
      );
      if (!accepted) {
        _emit(
          IapPurchaseUpdate(
            IapPurchaseStatus.error,
            sku: product.id,
            error: const IapException.client(IapErrorCode.unknown),
          ),
        );
      }
    } on Object catch (e) {
      _emit(
        IapPurchaseUpdate(
          IapPurchaseStatus.error,
          sku: product.id,
          error: IapException(code: IapErrorCode.unknown, cause: e),
        ),
      );
    }
  }

  /// Ask the store to redeliver any owned, non-consumed purchases so we can
  /// verify and credit missed transactions (crash between pay and verify).
  Future<void> restorePurchases() async {
    if (!_storeAvailable) return;
    _ref
        .read(analyticsServiceProvider)
        .track(AnalyticsEvents.iapRestoreAttempted);
    try {
      await _iap.restorePurchases();
    } on Object catch (e) {
      debugPrint('IAP: restorePurchases threw: $e');
    }
  }

  Future<void> _onPurchaseUpdate(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      await _handleSingle(purchase);
    }
  }

  Future<void> _handleSingle(PurchaseDetails purchase) async {
    switch (purchase.status) {
      case PurchaseStatus.pending:
        _emit(
          IapPurchaseUpdate(
            IapPurchaseStatus.pending,
            sku: purchase.productID,
          ),
        );
        return;

      case PurchaseStatus.canceled:
        _emit(
          IapPurchaseUpdate(
            IapPurchaseStatus.cancelled,
            sku: purchase.productID,
          ),
        );
        _ref.read(analyticsServiceProvider).track(
              AnalyticsEvents.iapPurchaseCancelled,
              props: {'sku': purchase.productID},
            );
        if (purchase.pendingCompletePurchase) {
          await _iap.completePurchase(purchase);
        }
        return;

      case PurchaseStatus.error:
        _emit(
          IapPurchaseUpdate(
            IapPurchaseStatus.error,
            sku: purchase.productID,
            error: IapException(
              code: IapErrorCode.unknown,
              cause: purchase.error,
            ),
          ),
        );
        if (purchase.pendingCompletePurchase) {
          await _iap.completePurchase(purchase);
        }
        return;

      case PurchaseStatus.purchased:
      case PurchaseStatus.restored:
        await _verifyAndCredit(purchase);
        return;
    }
  }

  Future<void> _verifyAndCredit(PurchaseDetails purchase) async {
    _emit(
      IapPurchaseUpdate(
        IapPurchaseStatus.verifying,
        sku: purchase.productID,
      ),
    );

    final repo = _ref.read(iapRepositoryProvider);
    final analytics = _ref.read(analyticsServiceProvider);
    try {
      final result = await repo.verifyReceipt(purchase);
      _emit(
        IapPurchaseUpdate(
          IapPurchaseStatus.success,
          sku: purchase.productID,
          coinsCredited: result.coinsCredited,
          balanceAfter: result.balanceAfter,
        ),
      );
      analytics.track(
        purchase.status == PurchaseStatus.restored
            ? AnalyticsEvents.iapRestoreSucceeded
            : AnalyticsEvents.iapPurchaseSucceeded,
        props: {
          'sku': purchase.productID,
          'coins_credited': result.coinsCredited,
          'already_processed': result.alreadyProcessed,
        },
      );
    } on IapException catch (e) {
      _emit(
        IapPurchaseUpdate(
          IapPurchaseStatus.error,
          sku: purchase.productID,
          error: e,
        ),
      );
      analytics.track(
        AnalyticsEvents.iapPurchaseFailed,
        props: {
          'sku': purchase.productID,
          'code': e.code.name,
        },
      );
    } on Object catch (e) {
      _emit(
        IapPurchaseUpdate(
          IapPurchaseStatus.error,
          sku: purchase.productID,
          error: IapException(code: IapErrorCode.unknown, cause: e),
        ),
      );
      analytics.track(
        AnalyticsEvents.iapPurchaseFailed,
        props: {
          'sku': purchase.productID,
          'code': 'unknown',
        },
      );
    } finally {
      if (purchase.pendingCompletePurchase) {
        try {
          await _iap.completePurchase(purchase);
        } on Object catch (e) {
          debugPrint('IAP: completePurchase threw: $e');
        }
      }
    }
  }

  void _emit(IapPurchaseUpdate u) {
    if (!_updates.isClosed) _updates.add(u);
  }

  bool get _isSupportedPlatform {
    if (kIsWeb) return false;
    try {
      return Platform.isAndroid || Platform.isIOS;
    } on Object {
      return false;
    }
  }

  void dispose() {
    unawaited(_subscription?.cancel());
    unawaited(_updates.close());
  }
}

final iapServiceProvider = Provider<IapService>((ref) {
  final service = IapService(ref);
  ref.onDispose(service.dispose);
  return service;
});
