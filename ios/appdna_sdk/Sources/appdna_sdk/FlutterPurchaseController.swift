#if !APPDNA_CORE_BUNDLED
import AppDNASDK
#endif
import Foundation

/// SPEC-557 — the native half of a Dart purchase controller. Thin by design (ADR-001): it forwards the
/// native SDK's purchase / restore request to Dart over the sync-callback channel and decodes Dart's
/// answer into the native outcome. Every decision (events, paywall routing) stays in the native SDK.
final class FlutterPurchaseController: AppDNAPurchaseController {
    /// A store sheet can stay up for minutes; this is only the "Dart never answered" guard.
    static let answerTimeout: TimeInterval = 30 * 60

    private let invoker: () -> SyncCallbackInvoker?

    init(invoker: @escaping () -> SyncCallbackInvoker?) {
        self.invoker = invoker
    }

    struct BridgeError: LocalizedError {
        let message: String
        var errorDescription: String? { message }
    }

    func purchase(productId: String, context: AppDNAPurchaseContext) async -> AppDNAPurchaseOutcome {
        guard let invoker = invoker() else {
            return .failed(BridgeError(message: "The Dart purchase controller is not reachable."))
        }
        var args: [String: Any] = ["productId": productId]
        if let paywallId = context.paywallId { args["paywallId"] = paywallId }
        return Self.purchaseOutcome(await invoker.invokeDart("purchaseControllerPurchase", args, timeout: Self.answerTimeout))
    }

    func restorePurchases() async -> AppDNARestoreOutcome {
        guard let invoker = invoker() else {
            return .failed(BridgeError(message: "The Dart purchase controller is not reachable."))
        }
        return Self.restoreOutcome(await invoker.invokeDart("purchaseControllerRestore", [:], timeout: Self.answerTimeout))
    }

    /// Dart's `AppDNAPurchaseOutcome.toMap()` → the native outcome. No answer is a failure, never a purchase.
    static func purchaseOutcome(_ answer: Any?) -> AppDNAPurchaseOutcome {
        guard let map = answer as? [String: Any], let type = map["type"] as? String else {
            return .failed(BridgeError(message: "The Dart purchase controller returned no outcome."))
        }
        switch type {
        case "purchased":
            return .purchased(transactionId: map["transactionId"] as? String,
                              originalTransactionId: map["originalTransactionId"] as? String)
        case "cancelled": return .cancelled
        case "pending": return .pending
        default: return .failed(BridgeError(message: (map["message"] as? String) ?? "The purchase failed."))
        }
    }

    static func restoreOutcome(_ answer: Any?) -> AppDNARestoreOutcome {
        guard let map = answer as? [String: Any], map["type"] as? String == "restored" else {
            let message = ((answer as? [String: Any])?["message"] as? String) ?? "The Dart purchase controller returned no restore outcome."
            return .failed(BridgeError(message: message))
        }
        return .restored(productIds: (map["productIds"] as? [Any] ?? []).compactMap { $0 as? String })
    }
}
