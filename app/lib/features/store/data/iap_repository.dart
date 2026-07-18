import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:rivala/core/models/coin_pack.dart';
import 'package:rivala/core/models/iap_exception.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Result of a successful `verify-receipt` round-trip.
class VerifyReceiptResult {
  const VerifyReceiptResult({
    required this.alreadyProcessed,
    required this.coinsCredited,
    required this.balanceAfter,
    this.sku,
  });

  final bool alreadyProcessed;
  final int coinsCredited;
  final int balanceAfter;
  final String? sku;
}

class IapRepository {
  IapRepository(this._client);

  final SupabaseClient _client;

  /// Load active coin packs from the DB, hydrate with store [ProductDetails]
  /// for the current platform, and return the intersection.
  Future<List<CoinPack>> fetchCoinPacks() async {
    final rows = await _client
        .from('coin_packs')
        .select()
        .eq('is_active', true)
        // S114 — the column is `sort_order` (0007:53). `ordering` never
        // existed, so PostgREST answered 400 and this whole method threw:
        // the coin storefront rendered empty on every device.
        .order('sort_order');

    final packRows = List<Map<String, dynamic>>.from(rows);
    if (packRows.isEmpty) return const <CoinPack>[];

    if (kIsWeb) return const <CoinPack>[];
    try {
      if (!Platform.isAndroid && !Platform.isIOS) return const <CoinPack>[];
    } on Object {
      return const <CoinPack>[];
    }

    final iap = InAppPurchase.instance;
    if (!await iap.isAvailable()) return const <CoinPack>[];

    final skus = packRows.map((r) => r['sku'] as String).toSet();
    final response = await iap.queryProductDetails(skus);
    if (response.error != null) {
      debugPrint('IAP: queryProductDetails error: ${response.error}');
    }

    final detailsBySku = <String, ProductDetails>{
      for (final d in response.productDetails) d.id: d,
    };

    final result = <CoinPack>[];
    for (final row in packRows) {
      final sku = row['sku'] as String;
      final details = detailsBySku[sku];
      if (details == null) continue;

      result.add(
        CoinPack(
          sku: sku,
          coins: (row['coins'] as num).toInt(),
          bonusCoins: ((row['bonus_coins'] as num?) ?? 0).toInt(),
          title: details.title,
          description: details.description,
          price: details.price,
          currencyCode: details.currencyCode,
          rawPrice: details.rawPrice.toDouble(),
          productDetails: details,
          ordering: ((row['sort_order'] as num?) ?? 0).toInt(),
          isPopular: (row['is_popular'] as bool?) ?? false,
          isBestValue: (row['is_best_value'] as bool?) ?? false,
        ),
      );
    }

    return result;
  }

  /// Call the `verify-receipt` Edge Function with platform-appropriate payload.
  /// Throws [IapException] on any server-side failure (34 wire codes bucketed
  /// to 12 via [IapException.fromServerError]).
  Future<VerifyReceiptResult> verifyReceipt(PurchaseDetails purchase) async {
    final platform = _platformName();
    if (platform == null) {
      throw const IapException.client(IapErrorCode.platformUnsupported);
    }

    final body = <String, dynamic>{
      'platform': platform,
      'product_id': purchase.productID,
      'transaction_id': purchase.purchaseID ?? '',
      if (platform == 'android')
        'purchase_token':
            purchase.verificationData.serverVerificationData,
      if (platform == 'ios')
        'receipt_data': purchase.verificationData.serverVerificationData,
    };

    try {
      final result = await _client.functions.invoke(
        'verify-receipt',
        body: body,
      );
      final data = result.data;
      if (data is! Map<String, dynamic>) {
        throw const IapException(code: IapErrorCode.unknown);
      }
      if (data['error'] != null) {
        throw IapException.fromServerError(data);
      }

      return VerifyReceiptResult(
        alreadyProcessed: (data['already_processed'] as bool?) ?? false,
        coinsCredited: ((data['coins_credited'] as num?) ?? 0).toInt(),
        balanceAfter: ((data['balance_after'] as num?) ?? 0).toInt(),
        sku: (data['pack'] as Map?)?['sku'] as String?,
      );
    } on FunctionException catch (e) {
      final details = e.details;
      if (details is Map<String, dynamic> && details['error'] != null) {
        throw IapException.fromServerError(details);
      }
      throw IapException(code: IapErrorCode.internalError, cause: e);
    } on IapException {
      rethrow;
    } catch (e) {
      throw IapException(code: IapErrorCode.internalError, cause: e);
    }
  }

  String? _platformName() {
    if (kIsWeb) return null;
    try {
      if (Platform.isAndroid) return 'android';
      if (Platform.isIOS) return 'ios';
    } on Object {
      return null;
    }
    return null;
  }
}

final iapRepositoryProvider = Provider<IapRepository>((ref) {
  return IapRepository(ref.watch(supabaseClientProvider));
});

/// Coin packs for the Store screen — refreshed on every screen entry.
final coinPacksProvider = FutureProvider.autoDispose<List<CoinPack>>((ref) {
  return ref.watch(iapRepositoryProvider).fetchCoinPacks();
});
