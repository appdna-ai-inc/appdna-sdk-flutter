package com.appdna.flutter

import ai.appdna.sdk.billing.Entitlement
import ai.appdna.sdk.billing.ProductInfo
import ai.appdna.sdk.billing.PurchaseResult

/**
 * DTO marshalling for the billing types the plugin bridges to Dart.
 *
 * These `toMap()` extensions previously lived in the native SDK; sdk-android 1.0.39
 * no longer exposes them, and per ADR-001 the thin wrapper owns channel marshalling.
 * The keys match the Dart parsers in `lib/billing.dart` (Entitlement.fromMap /
 * ProductInfo.fromMap / PurchaseResult.fromMap).
 */

internal fun Entitlement.toMap(): Map<String, Any?> = mapOf(
    "productId" to productId,
    "store" to store,
    "status" to status,
    "expiresAt" to expiresAt,
    "isTrial" to isTrial,
    "offerType" to offerType,
)

/**
 * The Dart `restorePurchases()` answer: every entitlement in [current] (`getEntitlements()` after the
 * restore, the shape it always had), then one row for each id in [restored] that [current] does not hold.
 *
 * Native `restorePurchases()` returns product ids only. Under a purchase controller the restore runs
 * through the host's provider and `getEntitlements()` does not see it, so those ids are the whole answer.
 * Their row is the one native itself builds for a controller restore (`NativeBillingManager`
 * `restoreThroughController`): `google_play`, `active`, no expiry, not a trial, no offer — native knows
 * nothing more about a product the provider restored.
 */
internal fun restoredEntitlementMaps(restored: List<String>, current: List<Entitlement>): List<Map<String, Any?>> {
    val held = current.map { it.productId }.toSet()
    val extra = restored.filter { it.isNotBlank() && it !in held }.distinct().map {
        mapOf(
            "productId" to it,
            "store" to "google_play",
            "status" to "active",
            "expiresAt" to null,
            "isTrial" to false,
            "offerType" to null,
        )
    }
    return current.map { it.toMap() } + extra
}

internal fun ProductInfo.toMap(): Map<String, Any?> = mapOf(
    "id" to id,
    "name" to name,
    "description" to description,
    // Dart reads `displayPrice` (native formattedPrice) + `price` as a double
    // (native priceMicros are 1e6 * the unit price).
    "displayPrice" to formattedPrice,
    "price" to priceMicros / 1_000_000.0,
    "currencyCode" to currencyCode,
    "offerToken" to offerToken,
)

internal fun PurchaseResult.toMap(): Map<String, Any?> = when (this) {
    is PurchaseResult.Purchased -> mapOf("status" to "purchased", "entitlement" to entitlement.toMap())
    is PurchaseResult.Failed -> mapOf("status" to "failed", "error" to error)
    PurchaseResult.Cancelled -> mapOf("status" to "cancelled")
    PurchaseResult.Pending -> mapOf("status" to "pending")
    PurchaseResult.Unknown -> mapOf("status" to "unknown")
}
