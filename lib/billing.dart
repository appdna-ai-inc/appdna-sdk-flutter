import 'dart:async';
import 'package:flutter/services.dart';
import 'generated/delegates.dart';

/// Represents a user's entitlement to a product or subscription.
class Entitlement {
  final String productId;
  final String store;
  final String status;
  final String? expiresAt;
  final bool isTrial;
  final String? offerType;

  Entitlement({
    required this.productId,
    required this.store,
    required this.status,
    this.expiresAt,
    this.isTrial = false,
    this.offerType,
  });

  factory Entitlement.fromMap(Map<dynamic, dynamic> map) {
    return Entitlement(
      productId: map['productId'] ?? '',
      store: map['store'] ?? '',
      status: map['status'] ?? '',
      expiresAt: map['expiresAt'],
      isTrial: map['isTrial'] ?? false,
      offerType: map['offerType'],
    );
  }
}

/// Result of a purchase operation.
class PurchaseResult {
  /// Status of the purchase: purchased, cancelled, pending, or unknown.
  final String status;

  /// The entitlement granted by the purchase, if successful.
  final Entitlement? entitlement;

  PurchaseResult({required this.status, this.entitlement});

  factory PurchaseResult.fromMap(Map<dynamic, dynamic> map) {
    return PurchaseResult(
      status: map['status'] ?? 'unknown',
      entitlement: map['entitlement'] != null
          ? Entitlement.fromMap(map['entitlement'])
          : null,
    );
  }
}

/// Localized product information from the app store.
class ProductInfo {
  final String id;
  final String name;
  final String description;
  final String displayPrice;
  final double price;
  final String? offerToken;

  ProductInfo({
    required this.id,
    required this.name,
    required this.description,
    required this.displayPrice,
    required this.price,
    this.offerToken,
  });

  factory ProductInfo.fromMap(Map<dynamic, dynamic> map) {
    return ProductInfo(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      displayPrice: map['displayPrice'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      offerToken: map['offerToken'],
    );
  }
}

/// where a controller purchase came from. [paywallId] is null for a
/// direct `purchase()`.
class AppDNAPurchaseContext {
  final String? paywallId;
  const AppDNAPurchaseContext({this.paywallId});
}

/// What a controller purchase ended in. Return the STORE transaction id when
/// your provider gives one (iOS: the StoreKit transaction id; Android: the Play
/// order id `GPA.…`) so the purchase counts once against your provider's webhook.
class AppDNAPurchaseOutcome {
  final String type;
  final String? transactionId;
  final String? originalTransactionId;
  final String? message;
  const AppDNAPurchaseOutcome._(this.type,
      {this.transactionId, this.originalTransactionId, this.message});

  const AppDNAPurchaseOutcome.purchased(
      {String? transactionId, String? originalTransactionId})
      : this._('purchased',
            transactionId: transactionId,
            originalTransactionId: originalTransactionId);
  const AppDNAPurchaseOutcome.cancelled() : this._('cancelled');
  const AppDNAPurchaseOutcome.pending() : this._('pending');
  const AppDNAPurchaseOutcome.failed([String? message])
      : this._('failed', message: message);

  Map<String, dynamic> toMap() => {
        'type': type,
        if (transactionId != null) 'transactionId': transactionId,
        if (originalTransactionId != null)
          'originalTransactionId': originalTransactionId,
        if (message != null) 'message': message,
      };
}

/// What a controller restore ended in.
class AppDNARestoreOutcome {
  final String type;
  final List<String> productIds;
  final String? message;
  const AppDNARestoreOutcome._(this.type,
      {this.productIds = const [], this.message});

  const AppDNARestoreOutcome.restored(List<String> productIds)
      : this._('restored', productIds: productIds);
  const AppDNARestoreOutcome.failed([String? message])
      : this._('failed', message: message);

  Map<String, dynamic> toMap() => {
        'type': type,
        'productIds': productIds,
        if (message != null) 'message': message,
      };
}

/// your purchase layer (RevenueCat, Adapty, …), as AppDNA sees it.
///
/// Under `billingProvider` `revenueCat` / `adapty`, an AppDNA paywall plan tap
/// calls [purchase] and its restore button calls [restorePurchases]; the native
/// SDK does the rest (events, paywall routing). The store sheet stays your
/// provider's.
abstract class AppDNAPurchaseController {
  Future<AppDNAPurchaseOutcome> purchase(
      String productId, AppDNAPurchaseContext context);
  Future<AppDNARestoreOutcome> restorePurchases();
}

/// Billing bridge for AppDNA in-app purchases.
///
/// Provides purchase, restore, product info, and entitlement streaming
/// via platform channels that delegate to native iOS/Android SDKs.
class AppDNABilling {
  static const MethodChannel _channel =
      MethodChannel('com.appdna.sdk/billing');
  static const EventChannel _entitlementChannel =
      EventChannel('com.appdna.sdk/entitlements');
  // The billing lifecycle delegate is fed by the native
  // BillingDelegateForwarder over this observe-only EventChannel (the same
  // `{type, args}` envelope every other delegate stream uses). The old wiring
  // set a handler on the `com.appdna.sdk/billing` COMMAND channel, which native
  // never invokes — the delegate was dead.
  static const EventChannel _delegateChannel =
      EventChannel('com.appdna.sdk/events/billing');
  AppDNABillingDelegate? _delegate;
  StreamSubscription? _delegateSub;
  // Store the callback-style entitlements subscription so a
  // re-registration cancels the prior one instead of stacking permanent listeners.
  StreamSubscription? _entitlementsCallbackSub;

  /// Set a delegate to receive billing lifecycle callbacks (purchases,
  /// failures, entitlement changes, restores, billing-unavailable).
  /// Pass `null` to clear the current delegate and stop listening.
  void setDelegate(AppDNABillingDelegate? delegate) {
    _delegate = delegate;
    _delegateSub?.cancel();
    _delegateSub = null;
    if (delegate == null) return;
    _delegateSub = _delegateChannel.receiveBroadcastStream().listen(_dispatch);
  }

  void _dispatch(dynamic raw) {
    if (raw is! Map) return;
    final type = raw['type'] as String?;
    final args =
        (raw['args'] as Map?)?.cast<String, dynamic>() ?? <String, dynamic>{};
    final d = _delegate;
    if (d == null || type == null) return;
    switch (type) {
      case 'onPurchaseCompleted':
        d.onPurchaseCompleted(
          args['productId'] as String? ?? '',
          (args['transaction'] as Map?)?.cast<String, dynamic>() ??
              <String, dynamic>{},
        );
        break;
      case 'onPurchaseFailed':
        // Generated delegate types this as `Object`; native sends a
        // { message, type } map. Pass through verbatim.
        d.onPurchaseFailed(
          args['productId'] as String? ?? '',
          args['error'] ?? const <String, dynamic>{},
        );
        break;
      case 'onEntitlementsChanged':
        // Each entry is an Entitlement-shaped map (productId/store/status/…);
        // the host parses via Entitlement.fromMap.
        final entitlements = (args['entitlements'] as List?)
                ?.map((e) => (e as Map).cast<String, dynamic>())
                .toList() ??
            <Map<String, dynamic>>[];
        d.onEntitlementsChanged(entitlements);
        break;
      case 'onRestoreCompleted':
        final restored = (args['restoredProductIds'] as List?)
                ?.map((e) => e.toString())
                .toList() ??
            const <String>[];
        d.onRestoreCompleted(restored);
        break;
      case 'onBillingUnavailable':
        d.onBillingUnavailable();
        break;
      default:
        // Unknown event — forward-compat with future native methods.
        break;
    }
  }

  /// Register a callback for entitlement changes.
  /// Alternative to the [onEntitlementsChanged] stream for delegate-style usage.
  void onEntitlementsChangedCallback(void Function(List<Entitlement>) callback) {
    _entitlementsCallbackSub?.cancel();
    _entitlementsCallbackSub = onEntitlementsChanged.listen(callback);
  }

  static AppDNAPurchaseController? _purchaseController;

  /// buy and restore through your own purchase layer. Pass `null`
  /// to remove it. Facade only: native calls it over the sync-callback channel.
  Future<void> setPurchaseController(
      AppDNAPurchaseController? controller) async {
    _purchaseController = controller;
    await _channel.invokeMethod(
        'setPurchaseControllerEnabled', {'enabled': controller != null});
  }

  /// Native's purchase request (sync-callback `purchaseControllerPurchase`).
  /// Internal: called by the plugin's sync-callback dispatcher.
  static Future<Map<String, dynamic>> handlePurchaseControllerPurchase(
      Map<String, dynamic> args) async {
    final controller = _purchaseController;
    if (controller == null) {
      return const AppDNAPurchaseOutcome.failed(
              'No AppDNA purchase controller is set.')
          .toMap();
    }
    try {
      final outcome = await controller.purchase(
          args['productId'] as String? ?? '',
          AppDNAPurchaseContext(paywallId: args['paywallId'] as String?));
      return outcome.toMap();
    } catch (e) {
      return AppDNAPurchaseOutcome.failed(e.toString()).toMap();
    }
  }

  /// Native's restore request (sync-callback `purchaseControllerRestore`).
  static Future<Map<String, dynamic>> handlePurchaseControllerRestore() async {
    final controller = _purchaseController;
    if (controller == null) {
      return const AppDNARestoreOutcome.failed(
              'No AppDNA purchase controller is set.')
          .toMap();
    }
    try {
      return (await controller.restorePurchases()).toMap();
    } catch (e) {
      return AppDNARestoreOutcome.failed(e.toString()).toMap();
    }
  }

  /// Purchase a product by its store product ID.
  ///
  /// On Android, pass [offerToken] for subscription offers (base plan tokens).
  /// Returns a [PurchaseResult] indicating the outcome.
  Future<PurchaseResult> purchase(String productId,
      {String? offerToken}) async {
    final result = await _channel.invokeMethod('purchase', {
      'productId': productId,
      'offerToken': offerToken,
    });
    return PurchaseResult.fromMap(Map<dynamic, dynamic>.from(result));
  }

  /// Restore previously purchased products.
  ///
  /// Syncs with the App Store / Google Play and returns all active
  /// entitlements, including every product the restore brought back. Under
  /// `billingProvider` `revenueCat` / `adapty` the restore runs through your
  /// purchase controller, and each product its `AppDNARestoreOutcome.restored`
  /// returned is in the list (`status` `active`; `expiresAt`, `isTrial` and
  /// `offerType` are unknown to the SDK for those). For the restored product
  /// ids alone, as the native SDKs return them, call
  /// [restorePurchaseProductIds].
  Future<List<Entitlement>> restorePurchases() async {
    final result = await _channel.invokeMethod('restorePurchases');
    return ((result as List?) ?? const [])
        .map((e) => Entitlement.fromMap(Map<dynamic, dynamic>.from(e as Map)))
        .toList();
  }

  /// Restore previously purchased products and return the restored
  /// **product ids**, exactly as the native iOS / Android SDKs and React
  /// Native return them. Under `billingProvider` `revenueCat` / `adapty` these
  /// are the ids your purchase controller's `AppDNARestoreOutcome.restored`
  /// returned. An empty list means nothing was restored. Throws the same
  /// `RESTORE_ERROR` as [restorePurchases].
  Future<List<String>> restorePurchaseProductIds() async {
    final result = await _channel.invokeMethod('restorePurchaseProductIds');
    return ((result as List?) ?? const []).map((e) => e.toString()).toList();
  }

  /// Get localized product information from the store.
  ///
  /// Pass a list of product IDs configured in App Store Connect / Google Play Console.
  Future<List<ProductInfo>> getProducts(List<String> productIds) async {
    final result =
        await _channel.invokeMethod('getProducts', {'productIds': productIds});
    return (result as List)
        .map((e) => ProductInfo.fromMap(Map<dynamic, dynamic>.from(e)))
        .toList();
  }

  /// Check if the user has an active subscription.
  Future<bool> hasActiveSubscription() async {
    return await _channel.invokeMethod('hasActiveSubscription');
  }

  /// Force a refresh of the native entitlement cache from
  /// the store / backend. Real on both platforms.
  Future<void> refreshEntitlementCache() async {
    await _channel.invokeMethod('refreshEntitlementCache');
  }

  /// Get all current entitlements for the user.
  Future<List<Entitlement>> getEntitlements() async {
    final result = await _channel.invokeMethod('getEntitlements');
    return (result as List)
        .map((e) => Entitlement.fromMap(Map<dynamic, dynamic>.from(e)))
        .toList();
  }

  /// Stream of entitlement changes.
  ///
  /// Emits updated entitlements when purchases, renewals, or revocations occur.
  Stream<List<Entitlement>> get onEntitlementsChanged {
    return _entitlementChannel
        .receiveBroadcastStream()
        .map((data) => (data as List)
            .map((e) => Entitlement.fromMap(Map<dynamic, dynamic>.from(e)))
            .toList());
  }
}
