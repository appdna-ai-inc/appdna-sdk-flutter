import Flutter
import UIKit
import XCTest
import StoreKit
import AppDNASDK
@testable import appdna_sdk

/**
 The native `parseOptions` mapping, on Flutter/iOS.

 ## Why this file exists

 It was the stock Flutter template — one empty `testExample()` — for the whole life of the plugin.
 AC-11 asks for native `parseOptions` unit tests, Swift AND Kotlin, for **RN *and* Flutter**, because
 both wrappers once hardcoded `?? 300` for `configTTL` and both once read the `framework` tag out of
 the host's own map. RN got its two suites. Flutter got the CODE FIX and nothing else. A guarantee
 that is only tested on one platform is a guarantee on one platform — and the two `parseOptions`
 implementations are separate hand-written functions, so "the Kotlin one is right" is not evidence
 about Swift. E7's `?? 300` — the wrapper literal that sat 12× below the native `configTTL` and made
 every wrapped app re-fetch its config twelve times as often as a native one — lived in a SWIFT file.

 A `flutter test` cannot reach any of this: it mocks the MethodChannel away, so it observes neither a
 Swift `??` default nor the tag the bridge injects. Only a native test does. `parseOptions` is
 `internal` (it was `private`) precisely so this file can call it — the AC's own testability
 prerequisite, which had never been applied on this platform.

 ## The oracle

 Every default is compared against `AppDNAOptions()`'s own value, never a literal. Asserting
 `configTTL == 3600` against a number written here would re-create the exact defect: a constant in
 the wrapper that agrees with nothing. If native moves, this test moves with it, and the wrapper is
 forced to move too.

 The one deliberate literal is the wire value `"flutter"`, because that string IS the contract (the
 `framework` column in BigQuery); mirroring it from the constant under test would assert nothing.

 ## Running it

     cd example/ios && xcodebuild test -workspace Runner.xcworkspace -scheme Runner \
       -destination 'platform=iOS Simulator,name=iPhone 15'

 The Podfile already declares `target 'RunnerTests' { inherit! :search_paths }`, which is what makes
 `@testable import appdna_sdk` (the pod's module name — `s.name` in the podspec) resolve.
 */
class RunnerTests: XCTestCase {

    private let plugin = AppdnaPlugin()

    /// The native defaults. The oracle — never a literal.
    private let defaults = AppDNAOptions()

    // MARK: - AC-11 leg 1: the `framework` tag

    func testFrameworkTagIsAlwaysFlutter() {
        // 🔴 The nil case. This returned a bare `AppDNAOptions()` — `framework: "native"` — so the tag
        // was injected on every other path and DROPPED on this one. A Flutter app whose options map
        // never arrives reported itself as a NATIVE app for the life of the process, and
        // `event-envelope.schema.ts` is `.catch('native')`: a wrong tag does not error, is not logged,
        // and is not metered. It just quietly lies in BigQuery.
        XCTAssertEqual(plugin.parseOptions(nil).framework, "flutter")
        XCTAssertEqual(plugin.parseOptions([:]).framework, "flutter")

        // The tag is INJECTED, never read from the host's map. A host must not be able to
        // set, spoof or omit its own attribution.
        XCTAssertEqual(plugin.parseOptions(["framework": "native"]).framework, "flutter")
        XCTAssertEqual(plugin.parseOptions(["framework": "react_native"]).framework, "flutter")

        // …and it is never the native default, which is what a dropped tag silently produces.
        XCTAssertNotEqual(plugin.parseOptions([:]).framework, defaults.framework)
    }

    func testFrameworkVersionIsCarriedThroughFromDart() {
        // ⚠ NOT the same rule as the tag. The Flutter wrapper's version lives in Dart
        // (`AppDNAOptions.toMap()` supplies it even on the bare `configure(apiKey:)` path), so native
        // passes it through rather than injecting it. What matters here is that the plumbing does not
        // DROP it: a nil `frameworkVersion` is what `diagnose()` and every event envelope reported for
        // two releases while the Dart constant was stale, and nothing noticed.
        // `check:wrapper-version-selfreport` owns the VALUE.
        XCTAssertEqual(plugin.parseOptions(["frameworkVersion": "1.2.3"]).frameworkVersion, "1.2.3")
        XCTAssertNil(plugin.parseOptions([:]).frameworkVersion)
    }

    // MARK: - AC-11 leg 2: `configTTL` (E7 — the 12× drift)

    func testConfigTTLDefaultsToTheNativeValueNotAWrapperLiteral() {
        XCTAssertEqual(plugin.parseOptions(nil).configTTL, defaults.configTTL)
        XCTAssertEqual(plugin.parseOptions([:]).configTTL, defaults.configTTL)

        // A host value is honored. A Dart `int` crosses the MethodChannel as an **NSNumber**, and
        // `as? TimeInterval` must still accept it — writing this as `["configTTL": 120]` would be a
        // Swift `Int`, which does NOT bridge to `TimeInterval`, and the test would prove the opposite
        // of what it appears to prove. The real dictionary comes from ObjC; model that.
        XCTAssertEqual(plugin.parseOptions(["configTTL": NSNumber(value: 120)]).configTTL, 120)
        XCTAssertEqual(plugin.parseOptions(["configTTL": 120.0]).configTTL, 120)
    }

    func testTheOtherScalarsAlsoDefaultToNative() {
        let d = plugin.parseOptions([:])
        XCTAssertEqual(d.flushInterval, defaults.flushInterval)
        XCTAssertEqual(d.batchSize, defaults.batchSize)
        XCTAssertEqual(d.vetoTimeout, defaults.vetoTimeout)
        XCTAssertEqual(d.requireConsent, defaults.requireConsent)

        let set = plugin.parseOptions([
            "flushInterval": NSNumber(value: 5),
            "batchSize": NSNumber(value: 7),
            "vetoTimeout": NSNumber(value: 11),
            "requireConsent": true,
        ])
        XCTAssertEqual(set.flushInterval, 5)
        XCTAssertEqual(set.batchSize, 7)
        XCTAssertEqual(set.vetoTimeout, 11)
        XCTAssertTrue(set.requireConsent)
    }

    /// The runtime settings reach native only when the host set them: native resolves host option >
    /// bootstrap `settings` > default, so a value the plugin filled in (it used `?? 30` / `?? 20`) would read
    /// as the host's own and beat the server's.
    func testRuntimeSettingsAreUnsetUnlessTheHostSetThem() {
        let unset = plugin.parseOptions([:])
        XCTAssertNil(unset.requestedFlushInterval)
        XCTAssertNil(unset.requestedBatchSize)
        XCTAssertNil(unset.requestedConfigTTL)
        let some = plugin.parseOptions(["batchSize": NSNumber(value: 7)])
        XCTAssertEqual(some.requestedBatchSize, 7)
        XCTAssertNil(some.requestedFlushInterval)
        XCTAssertNil(some.requestedConfigTTL)
    }

    // MARK: - AC-11 leg 3: `billingProvider`

    func testBillingProviderBareStrings() {
        XCTAssertEqual(plugin.parseOptions(["billingProvider": "revenueCat"]).billingProvider, BillingProvider.revenueCat)
        XCTAssertEqual(plugin.parseOptions(["billingProvider": "storeKit2"]).billingProvider, BillingProvider.storeKit2)
        // `BillingProvider.none`, spelled out: a bare `.none` inside XCTAssertEqual's generic overloads
        // binds to `Optional.none` and the assertion silently changes meaning.
        XCTAssertEqual(plugin.parseOptions(["billingProvider": "none"]).billingProvider, BillingProvider.none)
    }

    func testBillingProviderAdaptyCarriesItsKey() {
        XCTAssertEqual(
            plugin.parseOptions(["billingProvider": ["type": "adapty", "apiKey": "public_live_abc"]]).billingProvider,
            BillingProvider.adapty(apiKey: "public_live_abc")
        )
    }

    func testBillingProviderFallsBackToTheNativeDefaultWhenAbsentOrUnknown() {
        XCTAssertEqual(plugin.parseOptions([:]).billingProvider, defaults.billingProvider)
        XCTAssertEqual(plugin.parseOptions(["billingProvider": "paddle"]).billingProvider, defaults.billingProvider)
    }

    /// The provider goes through the core's `BillingProvider.fromWire`, like every
    /// other bridge. A bare `"adapty"` or a key-less map used to become `.adapty(apiKey: "")`, which every
    /// other bridge refuses; it is now refused here too, and falls back to the native default.
    func testKeylessAdaptyIsRefusedAndFallsBackToTheDefault() {
        XCTAssertEqual(plugin.parseOptions(["billingProvider": "adapty"]).billingProvider, defaults.billingProvider)
        XCTAssertEqual(plugin.parseOptions(["billingProvider": ["type": "adapty"]]).billingProvider, defaults.billingProvider)
        XCTAssertEqual(
            plugin.parseOptions(["billingProvider": ["type": "adapty", "apiKey": ""]]).billingProvider,
            defaults.billingProvider
        )
        XCTAssertEqual(defaults.billingProvider, BillingProvider.storeKit2)
    }

    /// A zero, negative or non-numeric vetoTimeout is the native default, mapped in
    /// `parseOptions` so `diagnose()` and the bridge's invoker (written from this value in `configure`)
    /// agree.
    func testNonPositiveVetoTimeoutIsTheNativeDefault() {
        XCTAssertEqual(plugin.parseOptions(["vetoTimeout": NSNumber(value: 0)]).vetoTimeout, defaults.vetoTimeout)
        XCTAssertEqual(plugin.parseOptions(["vetoTimeout": NSNumber(value: -3)]).vetoTimeout, defaults.vetoTimeout)
        XCTAssertEqual(plugin.parseOptions(["vetoTimeout": "ten"]).vetoTimeout, defaults.vetoTimeout)
        XCTAssertEqual(plugin.parseOptions(["vetoTimeout": NSNumber(value: 150)]).vetoTimeout, 150)
    }

    /// The sign-in floor the onBeforeStepAdvance call site takes `max` with.
    func testSignInFloorAppliesOnlyToAuthActions() {
        let configured = plugin.parseOptions(["vetoTimeout": NSNumber(value: 5)]).vetoTimeout
        let wait: ([String: Any]?) -> TimeInterval = {
            max(configured, StepAdvanceResult.minimumBridgeTimeout(stepData: $0) ?? 0)
        }
        XCTAssertEqual(wait(["action": "social_login"]), 120)
        XCTAssertEqual(wait(["action": "email_login"]), 120)
        XCTAssertEqual(wait(["action": "next"]), 5)
        XCTAssertEqual(wait(nil), 5)
    }

    /// `skipToWithData` is an accepted alias of `skipTo`. It is in the auth gate's
    /// list of explicit decisions, so without its own decoder case it fell to `default: .proceed` and
    /// ADVANCED the step instead of skipping. Android and React Native already map both names.
    func testSkipToWithDataDecodesAsASkipNotAProceed() {
        switch OnboardingDelegateForwarder.stepAdvanceResult(
            from: ["type": "skipToWithData", "stepId": "plan", "data": ["k": "v"]]
        ) {
        case .skipToWithData(let stepId, let data):
            XCTAssertEqual(stepId, "plan")
            XCTAssertEqual(data["k"] as? String, "v")
        default:
            XCTFail("skipToWithData with data must decode as .skipToWithData")
        }
        switch OnboardingDelegateForwarder.stepAdvanceResult(from: ["type": "skipToWithData", "stepId": "plan"]) {
        case .skipTo(let stepId):
            XCTAssertEqual(stepId, "plan")
        default:
            XCTFail("skipToWithData without data must decode as .skipTo")
        }
        XCTAssertTrue(OnboardingDelegateForwarder.isExplicitDecision(["type": "skipToWithData", "stepId": "plan"]))
    }

    /// A `skipTo` whose `stepId` is missing or blank names no step: not a skip, and not an
    /// explicit decision, so the auth gate blocks it on a sign-in step (it used to decode to
    /// `.skipTo("")`, which advanced). Mirrors `delegate_contracts/skip_to_without_step_id_is_not_a_decision`.
    func testSkipToWithoutAStepIdIsNeitherASkipNorADecision() {
        for reply in [["type": "skipTo"], ["type": "skipTo", "stepId": ""], ["type": "skipTo", "stepId": 42],
                      ["type": "skipToWithData", "data": ["plan": "pro"]]] as [[String: Any]] {
            XCTAssertFalse(OnboardingDelegateForwarder.isExplicitDecision(reply), "\(reply)")
        }
        guard case .proceed = OnboardingDelegateForwarder.stepAdvanceResult(from: ["type": "skipTo", "stepId": "  "]) else {
            return XCTFail("a blank stepId off a sign-in step proceeds")
        }
        guard case .proceedWithData(let data) = OnboardingDelegateForwarder.stepAdvanceResult(
            from: ["type": "skipToWithData", "data": ["plan": "pro"]]
        ) else { return XCTFail("no stepId + data → proceedWithData") }
        XCTAssertEqual(data["plan"] as? String, "pro")
        XCTAssertTrue(OnboardingDelegateForwarder.isExplicitDecision(["type": "skipTo", "stepId": "plan_step"]))
    }

    /// The Dart side of the sync channel: records the call and answers with `reply`; with no reply it stays silent.
    private final class FakeDart: NSObject, FlutterBinaryMessenger {
        private let codec = FlutterStandardMethodCodec.sharedInstance()
        private let reply: Any?
        private let silent: Bool
        private(set) var calls: [FlutterMethodCall] = []
        init(reply: Any?, silent: Bool = false) { self.reply = reply; self.silent = silent }
        func send(onChannel channel: String, message: Data?) { send(onChannel: channel, message: message, binaryReply: nil) }
        func send(onChannel channel: String, message: Data?, binaryReply callback: FlutterBinaryReply?) {
            if let message { calls.append(codec.decodeMethodCall(message)) }
            if !silent { callback?(codec.encodeSuccessEnvelope(reply)) }
        }
        func setMessageHandlerOnChannel(_ channel: String, binaryMessageHandler handler: FlutterBinaryMessageHandler?) -> FlutterBinaryMessengerConnection { 0 }
        func cleanUpConnection(_ connection: FlutterBinaryMessengerConnection) {}
    }

    private func signInAnswer(_ dart: FakeDart) async -> Bool {
        let invoker = SyncCallbackInvoker(channel: FlutterMethodChannel(name: "test/sync", binaryMessenger: dart), timeout: 0.3)
        let forwarder = OnboardingDelegateForwarder()
        forwarder.invoker = invoker   // weak: `invoker` is held here until the answer is back
        let taken = await forwarder.onSignInRequested(flowId: "flow", stepId: "welcome")
        withExtendedLifetime(invoker) {}
        return taken
    }

    /// The app's answer to a `sign_in` press, over the REAL method channel codec, invoker and forwarder to the Bool core acts
    /// on: only `true` means "my app signs the user in" (core ends the flow); anything else lets core open the in-flow step.
    @MainActor
    func testTheAppsSignInAnswerReachesCoreAndOnlyTrueTakesIt() async {
        for (reply, expected) in [(true, true), (false, false), (1, false), ("true", false), (nil, false)] as [(Any?, Bool)] {
            let dart = FakeDart(reply: reply)
            let taken = await signInAnswer(dart)
            XCTAssertEqual(taken, expected, "Dart answered \(String(describing: reply))")
            XCTAssertEqual(dart.calls.map(\.method), ["onSignInRequested"])
            XCTAssertEqual(dart.calls.first?.arguments as? [String: String], ["flowId": "flow", "stepId": "welcome"])
        }
        let silent = FakeDart(reply: nil, silent: true)
        let unanswered = await signInAnswer(silent)
        XCTAssertFalse(unanswered, "Dart never answers: core opens the in-flow sign-in step")
        XCTAssertEqual(silent.calls.count, 1, "control: it was asked")
    }

    /// With no invoker nobody can answer, and silence never lets a sign-in action
    /// through. It used to return `.proceed` for every step.
    func testNoInvokerBlocksASignInActionAndProceedsAnOrdinaryStep() async {
        let forwarder = OnboardingDelegateForwarder()
        XCTAssertNil(forwarder.invoker)
        let signIn = await forwarder.onBeforeStepAdvance(
            flowId: "f", fromStepId: "s", stepIndex: 0, stepType: "form",
            responses: [:], stepData: ["action": "login"]
        )
        guard case .block(let message) = signIn else {
            return XCTFail("a sign-in action with no invoker must block, got \(signIn)")
        }
        XCTAssertFalse(message.isEmpty)
        let ordinary = await forwarder.onBeforeStepAdvance(
            flowId: "f", fromStepId: "s", stepIndex: 0, stepType: "form",
            responses: [:], stepData: nil
        )
        guard case .proceed = ordinary else {
            return XCTFail("an ordinary step with no invoker keeps the native default, got \(ordinary)")
        }
    }

    /// PURCHASE_ERROR / RESTORE_ERROR carry `details.errorType` (was nil).
    func testBillingErrorDetailsCarryTheErrorType() {
        let refused = BillingError.providerNotAvailable("RevenueCat: purchases are made by RevenueCat in your app")
        XCTAssertEqual(BillingMappers.errorDetails(refused)["errorType"] as? String, "providerNotAvailable")
        XCTAssertEqual(BillingMappers.errorDetails(refused)["errorType"] as? String, billingErrorType(refused))
        let other = NSError(domain: "AppDNA", code: 1, userInfo: [NSLocalizedDescriptionKey: "x"])
        XCTAssertEqual(BillingMappers.errorDetails(other)["errorType"] as? String, "unknown")
    }

    // MARK: - `logLevel`

    func testLogLevelMapsEveryWireValueAndDefaultsToNative() {
        XCTAssertEqual(plugin.parseOptions(["logLevel": "none"]).logLevel, LogLevel.none)
        XCTAssertEqual(plugin.parseOptions(["logLevel": "error"]).logLevel, LogLevel.error)
        XCTAssertEqual(plugin.parseOptions(["logLevel": "warning"]).logLevel, LogLevel.warning)
        XCTAssertEqual(plugin.parseOptions(["logLevel": "info"]).logLevel, LogLevel.info)
        XCTAssertEqual(plugin.parseOptions(["logLevel": "debug"]).logLevel, LogLevel.debug)
        XCTAssertEqual(plugin.parseOptions(["logLevel": "verbose"]).logLevel, defaults.logLevel)
        XCTAssertEqual(plugin.parseOptions([:]).logLevel, defaults.logLevel)
    }

    // MARK: - Fix wave: entitlement streams survive shutdown() → configure()

    private func postEntitlementsChanged() throws {
        let json = #"[{"productId":"pro","store":"app_store","status":"active","isTrial":false}]"#
        let entitlements = try JSONDecoder().decode([ServerEntitlement].self, from: Data(json.utf8))
        NotificationCenter.default.post(name: Notification.Name("com.appdna.entitlementsChanged"),
                                        object: nil, userInfo: ["entitlements": entitlements])
        RunLoop.current.run(until: Date().addingTimeInterval(0.3))
    }

    private func postWebEntitlementChanged() {
        NotificationCenter.default.post(name: Notification.Name("AppDNA.webEntitlementChanged"), object: nil)
        RunLoop.current.run(until: Date().addingTimeInterval(0.3))
    }

    /// OWNER-NAMED. The Dart `billing.onEntitlementsChanged` stream used a `didRegister` latch: native
    /// `shutdown()` drops every entitlement handler, the latch stayed set, and the stream never emitted
    /// again after `shutdown()` → `configure()`. The "configure" case now calls `reattachStreams()`.
    /// Exactly ONE emission per change (remove-then-add: no second handler stacks up).
    func testEntitlementStreamEmitsOnceAfterShutdownThenConfigure() throws {
        let plugin = AppdnaPlugin()
        let handler = BillingEntitlementStreamHandler(plugin: plugin)
        plugin.entitlementStreamHandler = handler
        var emissions = 0
        _ = handler.onListen(withArguments: nil) { _ in emissions += 1 }
        defer { _ = handler.onCancel(withArguments: nil) }

        try postEntitlementsChanged()
        XCTAssertEqual(emissions, 1, "a listening stream receives the change")

        AppDNA.shutdown()
        plugin.reattachStreams()   // what the "configure" method-call case does after AppDNA.configure
        RunLoop.current.run(until: Date().addingTimeInterval(0.5))  // let the async teardown land

        try postEntitlementsChanged()
        XCTAssertEqual(emissions, 2, "after shutdown() → configure() the stream must still emit, exactly once per change")

        plugin.reattachStreams()   // a second configure without a shutdown must not stack a handler
        try postEntitlementsChanged()
        XCTAssertEqual(emissions, 3, "re-attaching twice must not deliver a change twice")
    }

    /// Same latch on the web-entitlement stream (the plugin's own FlutterStreamHandler).
    func testWebEntitlementStreamEmitsAfterShutdownThenConfigure() {
        let plugin = AppdnaPlugin()
        var emissions = 0
        _ = plugin.onListen(withArguments: nil) { _ in emissions += 1 }
        defer { _ = plugin.onCancel(withArguments: nil) }

        postWebEntitlementChanged()
        XCTAssertEqual(emissions, 1)

        AppDNA.shutdown()
        plugin.reattachStreams()
        RunLoop.current.run(until: Date().addingTimeInterval(0.5))

        postWebEntitlementChanged()
        XCTAssertEqual(emissions, 2, "the web-entitlement stream must survive shutdown() → configure(), once per change")
    }

    /// Cancellation is decided by the typed error, never by the message text.
    func testUserCancellationIsTypedNotStringMatched() {
        XCTAssertTrue(BillingMappers.isUserCancellation(BillingError.userCancelled))
        XCTAssertTrue(BillingMappers.isUserCancellation(SKError(.paymentCancelled)))
        // RevenueCat's `ErrorCode.purchaseCancelledError` (an NSError in the "RevenueCat.ErrorCode" domain,
        // code 1) is a user cancel → `{status: "cancelled"}`; another RevenueCat error is not.
        XCTAssertTrue(BillingMappers.isUserCancellation(NSError(domain: "RevenueCat.ErrorCode", code: 1)))
        XCTAssertFalse(BillingMappers.isUserCancellation(NSError(domain: "RevenueCat.ErrorCode", code: 2)))
        let prose = NSError(domain: "x", code: 1, userInfo: [NSLocalizedDescriptionKey: "Request was cancelled by the server"])
        XCTAssertFalse(BillingMappers.isUserCancellation(prose), "an untyped error whose text says 'cancel' is not a user cancel")
        XCTAssertFalse(BillingMappers.isUserCancellation(CancellationError()), "a Task cancellation (shutdown) is not a user cancel")
        XCTAssertFalse(BillingMappers.isUserCancellation(BillingError.serverError("purchase cancelled upstream")))
    }

    /// `PurchaseResult.entitlement` carries the product's real expiry and status. NEGATIVE CONTROL: it was
    /// a placeholder — `expiresAt` nil, `status` "active" — whatever the store held.
    func testPurchaseResultEntitlementCarriesTheRealExpiry() {
        let tx = TransactionInfo(transactionId: "1", productId: "monthly", purchaseDate: Date())
        let expiry = Date(timeIntervalSince1970: 1_900_000_000)
        let map = tx.toPurchaseResultMap(entitlements: [
            Entitlement(identifier: "other", isActive: true, expiresAt: nil, productId: "other"),
            Entitlement(identifier: "monthly", isActive: true, expiresAt: expiry, productId: "monthly"),
        ])
        let entitlement = map["entitlement"] as? [String: Any?]
        XCTAssertEqual(entitlement?["expiresAt"] as? String, "2030-03-17T17:46:40Z")
        XCTAssertEqual(entitlement?["status"] as? String, "active")
        // No entry for the product (a consumable): the fallback.
        let fallback = tx.toPurchaseResultMap(entitlements: [])["entitlement"] as? [String: Any?]
        XCTAssertEqual(fallback?["status"] as? String, "active")
        XCTAssertNil(fallback?["expiresAt"] ?? nil)
    }

    /// The init event channel forwards the native `onInitDegraded` (it was a handler that never emitted, so
    /// `setInitDelegate` worked on Android only). NEGATIVE CONTROL: `makeInitStreamHandler()` returning a
    /// handler that does not register `AppDNA.initDelegate` → this fails (no delegate, no event).
    func testTheInitStreamForwardsOnInitDegraded() throws {
        let saved = AppDNA.initDelegate
        defer {
            AppDNA.initDelegate = saved
            InitDelegateFanOut.shared.pendingErrorForTesting = nil
        }
        // 🔴 These tests are HOSTED IN the example app, whose `initState` configures the SDK — and in CI
        // there is no Firebase plist, so `AppDNA.lastInitError` is really set by the time the tests run.
        // A joining forwarder is then legitimately handed that error, which has nothing to do with this
        // test. Silencing the hand-off makes the assertion about this test's own event. (The replay the
        // native setter makes is a separate matter, swallowed by signature — see the race test below.)
        InitDelegateFanOut.shared.pendingErrorForTesting = { nil }
        let handler: FlutterStreamHandler = AppdnaPlugin.makeInitStreamHandler()
        var events: [Any] = []
        XCTAssertNil(handler.onListen(withArguments: nil, eventSink: { events.append($0 as Any) }))
        let delegate = try XCTUnwrap(AppDNA.initDelegate, "listening did not register the native init delegate")

        struct Offline: LocalizedError { var errorDescription: String? { "Bootstrap failed: offline" } }
        delegate.onInitDegraded(reason: Offline())
        let deadline = Date().addingTimeInterval(2)
        while events.isEmpty && Date() < deadline { RunLoop.current.run(until: Date().addingTimeInterval(0.02)) }

        let envelope = try XCTUnwrap(events.first as? [String: Any], "no event reached the Dart stream")
        XCTAssertEqual(envelope["type"] as? String, "onInitDegraded")
        let error = (envelope["args"] as? [String: Any])?["error"] as? [String: Any]
        XCTAssertEqual(error?["message"] as? String, "Bootstrap failed: offline")
        XCTAssertEqual(error?["type"] as? String, "Offline")

        _ = handler.onCancel(withArguments: nil)
        XCTAssertNil(AppDNA.initDelegate, "cancelling the stream left the native delegate registered")
    }

    /// Several engines listen to the init stream at once: every one receives a degradation, one engine's cancel does
    /// not silence the others, a late joiner is replayed the pending error alone, and the `type` is the Android name.
    /// NEGATIVE CONTROL: the previous forwarder set `AppDNA.initDelegate = self` per listener — the first handler
    /// then receives nothing (the last listener won), and `b`'s cancel left `a` without a delegate.
    func testTheInitStreamFansOutToEveryListeningEngine() throws {
        let saved = AppDNA.initDelegate
        defer {
            AppDNA.initDelegate = saved
            InitDelegateFanOut.shared.pendingErrorForTesting = nil
            InitDelegateFanOut.shared.installReplayForTesting = nil
        }
        // The host app's own `lastInitError` is not what this test is about — see the note above.
        InitDelegateFanOut.shared.pendingErrorForTesting = { nil }
        func pump(until done: () -> Bool) {
            let deadline = Date().addingTimeInterval(2)
            while !done() && Date() < deadline { RunLoop.current.run(until: Date().addingTimeInterval(0.02)) }
        }
        func types(_ events: [Any]) -> [String?] {
            events.map { (($0 as? [String: Any])?["args"] as? [String: Any]).flatMap { ($0["error"] as? [String: Any])?["type"] as? String } }
        }
        let a: FlutterStreamHandler = AppdnaPlugin.makeInitStreamHandler()
        let b: FlutterStreamHandler = AppdnaPlugin.makeInitStreamHandler()
        var eventsA: [Any] = [], eventsB: [Any] = [], eventsC: [Any] = []
        XCTAssertNil(a.onListen(withArguments: nil, eventSink: { eventsA.append($0 as Any) }))
        XCTAssertNil(b.onListen(withArguments: nil, eventSink: { eventsB.append($0 as Any) }))
        let delegate = try XCTUnwrap(AppDNA.initDelegate)
        XCTAssertTrue(delegate === InitDelegateFanOut.shared, "the native delegate is not the fan-out")

        delegate.onInitDegraded(reason: AppDNAInitError.bootstrapFailed("offline"))
        pump { eventsA.count >= 1 && eventsB.count >= 1 }
        XCTAssertEqual(types(eventsA), ["BootstrapFailed"], "the first engine missed the degradation")
        XCTAssertEqual(types(eventsB), ["BootstrapFailed"])

        // One engine leaves: the other still listens.
        _ = b.onCancel(withArguments: nil)
        XCTAssertTrue(AppDNA.initDelegate === InitDelegateFanOut.shared, "one cancel cleared the delegate for every engine")
        delegate.onInitDegraded(reason: AppDNAInitError.subsystemFailed(name: "x", message: "y"))
        pump { eventsA.count >= 2 }
        XCTAssertEqual(types(eventsA), ["BootstrapFailed", "SubsystemFailed"])
        XCTAssertEqual(eventsB.count, 1, "a cancelled engine still received")

        // A late joiner is replayed the pending degradation — alone.
        InitDelegateFanOut.shared.pendingErrorForTesting = { AppDNAInitError.firebaseConfigMissing("no plist") }
        let c: FlutterStreamHandler = AppdnaPlugin.makeInitStreamHandler()
        XCTAssertNil(c.onListen(withArguments: nil, eventSink: { eventsC.append($0 as Any) }))
        pump { eventsC.count >= 1 }
        XCTAssertEqual(types(eventsC), ["FirebaseConfigMissing"])
        RunLoop.current.run(until: Date().addingTimeInterval(0.1))
        XCTAssertEqual(eventsA.count, 2, "the late joiner's replay reached an engine already listening")

        _ = a.onCancel(withArguments: nil)
        _ = c.onCancel(withArguments: nil)
        XCTAssertNil(AppDNA.initDelegate, "the last cancel left the fan-out registered")
        XCTAssertEqual(InitDelegateFanOut.shared.listenerCountForTesting, 0)
        XCTAssertEqual(initErrorTypeName(AppDNAInitError.unsupportedBlockType("z")), "UnsupportedBlockType")
    }

    /// The install-time replay is swallowed by SIGNATURE, not by a count.
    ///
    /// 🔴 CI found this one, and it is a real race, not a test artifact. Setting `AppDNA.initDelegate`
    /// makes the native SDK replay `lastInitError` asynchronously on main. The fan-out hands the joining
    /// forwarder that error directly, so it swallowed one `onInitDegraded` to avoid the duplicate — by
    /// COUNT. Whichever arrived first was eaten, so a genuine degradation raised before the replay landed
    /// was LOST, and the stale replay was delivered in its place. Observed on the runner as two
    /// `FirebaseConfigMissing` where one `BootstrapFailed` was expected.
    ///
    /// NEGATIVE CONTROL: restore `private var replaysToSwallow = 0` and the count-based swallow, and the
    /// first assertion below reports `["FirebaseConfigMissing"]` — the genuine degradation is gone.
    func testAGenuineDegradationBeforeTheInstallReplayIsNotSwallowed() throws {
        let saved = AppDNA.initDelegate
        let fanOut = InitDelegateFanOut.shared
        defer {
            AppDNA.initDelegate = saved
            fanOut.pendingErrorForTesting = nil
            fanOut.installReplayForTesting = nil
        }
        // Every error this test raises carries this marker, and only marked events are asserted on.
        //
        // 🔴 WHY A FILTER AND NOT AN EXACT ARRAY. Installing a delegate makes the SDK replay its real
        // `lastInitError`, and the host app around these tests really has one (no Firebase plist). Overriding
        // the arming below means that real replay no longer matches what is armed, so it is delivered — at a
        // moment nothing here controls. It is the host app's degradation, not this test's subject, so it is
        // filtered out by message instead of being raced against.
        let marker = "init-replay-race"
        func marked(_ events: [Any]) -> [String?] {
            events.compactMap { event -> String?? in
                guard let error = ((event as? [String: Any])?["args"] as? [String: Any])?["error"] as? [String: Any],
                      (error["message"] as? String)?.contains(marker) == true else { return nil }
                return error["type"] as? String
            }
        }
        // The pending error the native setter will replay. Delivered by hand below, because the real replay
        // cannot be scheduled from a test.
        let replay = AppDNAInitError.firebaseConfigMissing("\(marker) replay")
        fanOut.installReplayForTesting = { replay }
        fanOut.pendingErrorForTesting = { nil }   // the direct hand-off is not what this test is about
        AppDNA.initDelegate = nil                 // guarantees this join is the installing one

        let handler: FlutterStreamHandler = AppdnaPlugin.makeInitStreamHandler()
        var events: [Any] = []
        XCTAssertNil(handler.onListen(withArguments: nil, eventSink: { events.append($0 as Any) }))
        let delegate = try XCTUnwrap(AppDNA.initDelegate)
        XCTAssertTrue(delegate === fanOut, "this join did not install the fan-out, so no replay was armed")

        // The genuine degradation arrives FIRST — the order the counter got wrong.
        delegate.onInitDegraded(reason: AppDNAInitError.bootstrapFailed("\(marker) genuine"))
        // ...and the install replay lands second. It is the one that must be dropped.
        delegate.onInitDegraded(reason: replay)
        RunLoop.current.run(until: Date().addingTimeInterval(0.1))
        XCTAssertEqual(marked(events), ["BootstrapFailed"], "the genuine degradation was swallowed in place of the replay")

        // A second copy of the same signature is a genuine repeat, not the replay: it must get through.
        delegate.onInitDegraded(reason: replay)
        RunLoop.current.run(until: Date().addingTimeInterval(0.1))
        XCTAssertEqual(marked(events), ["BootstrapFailed", "FirebaseConfigMissing"], "the armed signature stayed armed and ate a genuine repeat")

        _ = handler.onCancel(withArguments: nil)
        XCTAssertNil(AppDNA.initDelegate, "cancelling left the fan-out registered")
    }

    // MARK: - LocationData -> channel map

    /// The location answer's provenance ids cross the method channel. `locationDataToMap` is a hand-written key list
    /// (internal so this test can call it): a key left out never reaches Dart, and `flutter test` mocks the channel
    /// away. Red control: remove `mapbox_id` from the mapper and this fails.
    func testLocationDataToMapCarriesProvenanceIds() throws {
        let resolved = try JSONDecoder().decode(LocationData.self, from: Data(#"{"formatted_address":"Porto, Porto, Portugal","city":"Porto","raw_query":"port","mapbox_id":"dXJuOm1ieHBsYzpwcm9iZQ","place_id":"probe-place-id"}"#.utf8))
        let out = AppdnaPlugin.locationDataToMap(resolved)
        XCTAssertEqual(out["mapbox_id"] as? String, "dXJuOm1ieHBsYzpwcm9iZQ")
        XCTAssertEqual(out["place_id"] as? String, "probe-place-id")
        let typed = try JSONDecoder().decode(LocationData.self, from: Data(#"{"formatted_address":"porto","raw_query":"porto"}"#.utf8))
        XCTAssertTrue(AppdnaPlugin.locationDataToMap(typed)["mapbox_id"] is NSNull)
    }
}
