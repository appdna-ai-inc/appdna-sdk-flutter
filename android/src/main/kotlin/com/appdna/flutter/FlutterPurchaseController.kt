package com.appdna.flutter

import android.app.Activity
import ai.appdna.sdk.billing.AppDNAPurchaseContext
import ai.appdna.sdk.billing.AppDNAPurchaseController
import ai.appdna.sdk.billing.AppDNAPurchaseOutcome
import ai.appdna.sdk.billing.AppDNARestoreOutcome

/**
 * SPEC-557 — the native half of a Dart purchase controller. Thin by design (ADR-001): it forwards the
 * native SDK's purchase / restore request to Dart over the sync-callback channel and decodes Dart's
 * answer into the native outcome. Every decision (events, paywall routing) stays in the native SDK.
 * The Dart provider plugin (purchases_flutter / adapty_flutter) finds the current Activity itself.
 */
internal class FlutterPurchaseController(
    private val invokeDart: suspend (method: String, args: Map<String, Any?>, timeoutMs: Long) -> Any?,
) : AppDNAPurchaseController {

    override suspend fun purchase(activity: Activity, productId: String, context: AppDNAPurchaseContext): AppDNAPurchaseOutcome =
        purchaseOutcome(invokeDart("purchaseControllerPurchase", mapOf("productId" to productId, "paywallId" to context.paywallId), ANSWER_TIMEOUT_MS))

    override suspend fun restorePurchases(): AppDNARestoreOutcome =
        restoreOutcome(invokeDart("purchaseControllerRestore", emptyMap(), ANSWER_TIMEOUT_MS))

    companion object {
        /** A store sheet can stay up for minutes; this is only the "Dart never answered" guard. */
        const val ANSWER_TIMEOUT_MS = 30L * 60 * 1000

        /** Dart's `AppDNAPurchaseOutcome.toMap()` → the native outcome. No answer is a failure, never a purchase. */
        fun purchaseOutcome(answer: Any?): AppDNAPurchaseOutcome {
            val map = answer as? Map<*, *>
                ?: return AppDNAPurchaseOutcome.Failed(IllegalStateException("The Dart purchase controller returned no outcome."))
            return when (map["type"]) {
                "purchased" -> AppDNAPurchaseOutcome.Purchased(orderId = map["transactionId"] as? String)
                "cancelled" -> AppDNAPurchaseOutcome.Cancelled
                "pending" -> AppDNAPurchaseOutcome.Pending
                else -> AppDNAPurchaseOutcome.Failed(Exception((map["message"] as? String) ?: "The purchase failed."))
            }
        }

        fun restoreOutcome(answer: Any?): AppDNARestoreOutcome {
            val map = answer as? Map<*, *>
            if (map?.get("type") != "restored") {
                return AppDNARestoreOutcome.Failed(Exception((map?.get("message") as? String) ?: "The Dart purchase controller returned no restore outcome."))
            }
            return AppDNARestoreOutcome.Restored((map["productIds"] as? List<*>).orEmpty().filterIsInstance<String>())
        }
    }
}
