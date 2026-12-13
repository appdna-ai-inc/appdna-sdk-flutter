library appdna_sdk;

import 'dart:async';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/services.dart';
import 'generated/delegates.dart';
import 'models/web_entitlement.dart';
import 'models/deferred_deep_link.dart';
import 'models/paywall_context.dart';
import 'models/appdna_options.dart';
import 'models/location_data.dart';
import 'billing.dart';

export 'models/web_entitlement.dart';
export 'models/deferred_deep_link.dart';
export 'models/paywall_context.dart';
export 'models/survey_result.dart';
export 'models/appdna_options.dart';
export 'models/location_data.dart';
// The route a `map` block draws, supplied by the host at runtime.
export 'models/map_route.dart';
export 'billing.dart';
export 'push.dart';

// Inline server-driven screen slot widget. Hosts the
// native AppDNAScreenSlot (SwiftUI / Compose) as a Flutter platform view.
export 'screen_slot.dart';

// Generated delegate interfaces are the canonical public API.
// These supersede the previously hand-written abstract classes that lived
// at the bottom of this file. Customer code that implemented the old
// classes continues to work because the generated ones are supersets.
export 'generated/delegates.dart';

// Generated DTOs. The `AppDNAEnvironment` DTO class collides with the
// legacy `AppDNAEnvironment` enum below (kept for `AppDNA.configure(env:)`
// backwards-compatibility), so we hide it from the public surface here.
// Once consumers migrate off the enum, the hide clause can be dropped and
// the enum renamed.
//
// `AppDNAPushPayload` / `AppDNAPushAction` are the CONFIG-wire
// push shape (snake_case: push_id/image_url + an `actions` ARRAY) modelled on
// the `push_payload/*` behavioral fixtures. They are NOT the runtime push
// object: the live `AppDNA.push.setDelegate` path delivers a raw camelCase
// `Map<String, dynamic>` (`pushId`/`imageUrl`/`data`/single `action:{type,value}`
// — see push.dart). A host that fed the runtime notification map into
// `AppDNAPushPayload.fromMap` would get a TypeError, so these config DTOs are
// hidden from the public surface to remove that trap.
export 'generated/dtos.dart'
    hide AppDNAEnvironment, AppDNAPushPayload, AppDNAPushAction;

enum AppDNAEnvironment { production, staging }

/// Main entry point for the AppDNA Flutter SDK.
/// Thin wrapper around native iOS/Android SDKs via platform channels.
class AppDNA {
  static const MethodChannel _channel = MethodChannel('com.appdna.sdk/main');
  static const EventChannel _webEntitlementChannel =
      EventChannel('com.appdna.sdk/web_entitlement');

  /// Initialize the SDK. Call once at app startup.
  /// Bidirectional sync-callback channel. Native invokes Dart on
  /// this channel for async return-value hooks + host-veto decisions and awaits the
  /// reply (the MethodChannel reply IS the correlation; native applies a
  /// timeout-default so a slow/absent host never deadlocks).
  static const MethodChannel _syncChannel =
      MethodChannel('com.appdna.sdk/sync_callbacks');
  static bool _syncCallbacksWired = false;

  /// The init-degradation delegate stream (iOS and Android).
  /// Native emits `onInitDegraded` here when the SDK runs degraded (for
  /// example, a failed bootstrap).
  static const EventChannel _initChannel =
      EventChannel('com.appdna.sdk/events/init');
  static AppDNAInitDelegate? _initDelegate;
  static StreamSubscription? _initSub;

  /// Backend-driven runtime-lock lifecycle stream. Native (iOS +
  /// Android) emits `onSdkRuntimeLocked` / `onSdkRuntimeUnlocked` here once per
  /// lock-state transition. Supported on BOTH platforms (unlike the init
  /// stream). Register via [AppDNA.setLifecycleDelegate].
  static const EventChannel _lifecycleChannel =
      EventChannel('com.appdna.sdk/events/lifecycle');
  static AppDNALifecycleDelegate? _lifecycleDelegate;
  static StreamSubscription? _lifecycleSub;

  static void _ensureSyncCallbacks() {
    if (_syncCallbacksWired) return;
    _syncCallbacksWired = true;
    _syncChannel.setMethodCallHandler(_handleSyncCallback);
  }

  /// Dispatches a native sync-callback to the registered host delegate and returns
  /// its result (Future for the async onboarding hooks; bool for the vetos). Returns
  /// the SDK's default when no delegate is registered so native proceeds normally.
  static Future<dynamic> _handleSyncCallback(MethodCall call) async {
    final args =
        (call.arguments as Map?)?.cast<String, dynamic>() ?? <String, dynamic>{};
    String s(String k) => args[k] as String? ?? '';
    int i(String k) => (args[k] as num?)?.toInt() ?? 0;
    Map<String, dynamic> m(String k) =>
        (args[k] as Map?)?.cast<String, dynamic>() ?? <String, dynamic>{};

    switch (call.method) {
      // ── Onboarding async return-value hooks (Phase 2a) ───────────────────
      case 'onBeforeStepAdvance':
        return await onboarding._delegate?.onBeforeStepAdvance(
          s('flowId'), s('fromStepId'), i('stepIndex'), s('stepType'),
          m('responses'), (args['stepData'] as Map?)?.cast<String, dynamic>(),
        );
      case 'onBeforeStepRender':
        return await onboarding._delegate?.onBeforeStepRender(
          s('flowId'), s('stepId'), i('stepIndex'), s('stepType'), m('responses'),
        );
      case 'onElementInteraction':
        return await onboarding._delegate?.onElementInteraction(
          s('flowId'), s('stepId'), s('blockId'), s('action'),
          args['value'] as String?, m('inputValues'),
        );
      // Live validation: no delegate answers `not_implemented`, so the field behaves like a plain text input at once.
      case 'onValidateInput':
        final validator = onboarding._delegate;
        if (validator == null) return const <String, dynamic>{'status': 'not_implemented'};
        return await validator.onValidateInput(s('flowId'), s('stepId'), s('fieldId'), s('value'));
      case 'onPermissionRequest':
        return await onboarding._delegate?.onPermissionRequest(s('permissionType'));
      // no delegate answers false (the SDK opens the in-flow sign-in step or ends the flow as a dismiss).
      case 'onSignInRequested':
        return await onboarding._delegate?.onSignInRequested(s('flowId'), s('stepId')) ?? false;
      // ── Host-veto decisions (D10; native seams land in Phase 2b) ─────────
      // Each veto may answer later (FutureOr<bool>), as on React Native; awaited either way.
      case 'shouldShowMessage':
        return await inAppMessages._delegate?.shouldShowMessage(s('messageId')) ?? true;
      case 'onScreenAction':
        return await screen._delegate?.onScreenAction(s('screenId'), m('action')) ?? true;
      case 'shouldOpen':
        return await deepLinks._delegate?.shouldOpen(s('url'), m('params')) ?? true;
      // Promo-code veto — completion-based natively. Default REJECT (false)
      // when no delegate is registered (native also rejects on timeout).
      // native asks the host's purchase controller to buy / restore.
      case 'purchaseControllerPurchase':
        return await AppDNABilling.handlePurchaseControllerPurchase(args);
      case 'purchaseControllerRestore':
        return await AppDNABilling.handlePurchaseControllerRestore();
      case 'onPromoCodeSubmit':
        return await paywall._delegate?.onPromoCodeSubmit(s('paywallId'), s('code')) ??
            false;
      default:
        return null;
    }
  }

  static Future<void> configure({
    required String apiKey,
    AppDNAEnvironment env = AppDNAEnvironment.production,
    AppDNAOptions? options,
  }) async {
    _ensureSyncCallbacks();
    // Always send an options map — even when the caller passes none — so `frameworkVersion`
    // reaches native on the common `configure(apiKey:)` path. The `framework` TAG is not in this
    // map at all: native injects it. It used to travel through here, which is exactly
    // what made it spoofable and what let a bare map mean "native".
    await _channel.invokeMethod('configure', {
      'apiKey': apiKey,
      'env': env.name,
      'options': (options ?? const AppDNAOptions()).toMap(),
    });
  }

  /// Set log verbosity level at runtime.
  /// Valid levels: 'none', 'error', 'warning', 'info', 'debug'.
  static void setLogLevel(String level) {
    _channel.invokeMethod('setLogLevel', {'level': level});
  }

  /// Hand AppDNA the install's attribution from your MMP's on-device callback (AppsFlyer
  /// `onInstallConversionData`, Adjust's attribution callback, Singular's attribution handler), so
  /// onboarding flows, paywalls, experiments and messages can target it at once, before any server
  /// postback.
  ///
  /// Standard fields (snake_case or camelCase): `network` (or `source`), `channel`, `campaign`,
  /// `campaign_id`, `adset`, `adset_id`, `ad`, `ad_id`, `creative`, `keyword`, `placement`, `site_id`,
  /// `is_organic`, `attribution_type`, `install_country`, `mmp`. Put the MMP's own parameters
  /// (`af_sub1`, `deep_link_value`, …) under `raw`; any other top-level key is kept under `raw` too.
  /// Audience rules read them as `attribution.<field>` and `attribution.param.<key>`. Stored on the
  /// device (it survives restarts and [reset]) and sent as the `attribution_set` event.
  static Future<void> setAttribution(Map<String, dynamic> attribution) async {
    await _channel.invokeMethod('setAttribution', {'attribution': attribution});
  }

  /// Completes with `true` once attribution is stored (at once if [setAttribution] was already
  /// called, on this or an earlier launch), or `false` after [timeoutMs] (default 1500) when none
  /// arrived, so the first onboarding or paywall can wait briefly for the MMP before falling back to
  /// the default. A wait that runs out is remembered: a later launch answers `false` at once.
  static Future<bool> waitForAttribution({int timeoutMs = 1500}) async {
    return await _channel.invokeMethod<bool>('waitForAttribution', {'timeoutMs': timeoutMs}) ?? false;
  }

  /// The anonymous id AppDNA keys this install's events by before (and after) [identify].
  ///
  /// Give it to your mobile measurement partner as its customer user id before the MMP's own start
  /// call, so the MMP's install postback carries it and AppDNA can join the install to this person.
  /// Stable for the life of the install: it survives restarts, [identify] and [reset]. On Android it is
  /// `null` until [configure] has been called; call it after [configure].
  static Future<String?> getAnonymousId() async {
    return _channel.invokeMethod<String>('getAnonymousId');
  }

  /// Identify a user.
  ///
  /// A trait value is a JSON value (string, number, bool, null, a map with string keys, a list) or a
  /// [LocationData], which is sent as its answer map ([LocationData.toMap]). Any other value cannot cross
  /// the platform channel: that trait alone is dropped, with a warning naming its key, and the call goes
  /// on.
  static Future<void> identify(String userId,
      {Map<String, dynamic>? traits}) async {
    await _channel.invokeMethod('identify', {
      'userId': userId,
      'traits': traits == null ? null : _channelTraits(traits),
    });
  }

  /// [traits] in the values the channel codec carries; see [identify].
  static Map<String, dynamic> _channelTraits(Map<String, dynamic> traits) {
    final out = <String, dynamic>{};
    final dropped = <String>[];
    traits.forEach((key, value) {
      final encoded = _channelValue(value);
      if (identical(encoded, _unencodable)) {
        dropped.add(key);
      } else {
        out[key] = encoded;
      }
    });
    if (dropped.isNotEmpty) {
      debugPrint('[AppDNA] identify: trait(s) $dropped dropped — a trait value must be a JSON value '
          '(string, number, bool, map, list) or LocationData');
    }
    return out;
  }

  static final Object _unencodable = Object();

  static Object? _channelValue(Object? value) {
    if (value == null || value is String || value is num || value is bool) return value;
    if (value is LocationData) return value.toMap();
    if (value is Map) {
      final out = <String, dynamic>{};
      for (final entry in value.entries) {
        final encoded = _channelValue(entry.value);
        if (entry.key is! String || identical(encoded, _unencodable)) return _unencodable;
        out[entry.key as String] = encoded;
      }
      return out;
    }
    if (value is List) {
      final out = <dynamic>[];
      for (final item in value) {
        final encoded = _channelValue(item);
        if (identical(encoded, _unencodable)) return _unencodable;
        out.add(encoded);
      }
      return out;
    }
    return _unencodable;
  }

  /// Clear user identity.
  static Future<void> reset() async {
    await _channel.invokeMethod('reset');
  }

  /// Report that the current user is a paying user this month .
  ///
  /// Call it whenever the user is in a paid state — it is idempotent within a month, because the
  /// meter counts distinct users. Do not try to detect the transition to paid; hosts get that
  /// wrong, and a missed transition is a missed month of revenue.
  ///
  /// There is no user-id parameter by design: the SDK uses the identity it already holds, so a
  /// host cannot report users that are not its own. The optional product and price are analytics
  /// only and never affect the bill.
  static Future<void> reportPayingUser({
    String? productId,
    int? priceCents,
    String? currency,
  }) async {
    await _channel.invokeMethod('reportPayingUser', {
      if (productId != null) 'productId': productId,
      if (priceCents != null) 'priceCents': priceCents,
      if (currency != null) 'currency': currency,
    });
  }

  /// Track a custom event.
  static Future<void> track(String event,
      {Map<String, dynamic>? properties}) async {
    await _channel.invokeMethod('track', {
      'event': event,
      'properties': properties,
    });
  }

  /// Force flush all queued events.
  static Future<void> flush() async {
    await _channel.invokeMethod('flush');
  }

  /// Present a paywall.
  ///
  /// 🔴 THIS RETURNED `Future<void>` AND THREW THE NATIVE ANSWER AWAY.
  ///
  /// Both natives return a Bool — false when the id is not in the published config, when the SDK is
  /// not configured yet, or when it is runtime-locked. This facade discarded it, so `await
  /// AppDNA.presentPaywall('typo_id')` completed SUCCESSFULLY and told a Flutter host the paywall had
  /// been shown. No paywall ever appeared. That is exactly the defect the Bool was added to fix, still
  /// live on Flutter — on the surface that takes the money.
  ///
  /// Returns false if nothing was presented.
  static Future<bool> presentPaywall(String id,
      {PaywallContext? context}) async {
    final shown = await _channel.invokeMethod<bool>('presentPaywall', {
      'id': id,
      'context': context?.toMap(),
    });
    return shown ?? false;
  }

  /// Present an onboarding flow.
  ///
  /// 🔴 THIS RETURNED `Future<void>` AND THREW THE NATIVE ANSWER AWAY — the same defect
  /// [presentPaywall] was fixed for, left live on onboarding.
  ///
  /// Both natives return a Bool (`AppDNA+Modules.swift` / `AppDNAModules.kt` `present(...)`), false
  /// when the flow id is not in the published config, when the SDK is not configured yet, or when
  /// there is no view controller / Activity to present from. Discarding it meant
  /// `await AppDNA.presentOnboarding('typo_id')` completed SUCCESSFULLY with no onboarding on
  /// screen, and a Flutter host had no way to tell that from a flow that ran. Found while building
  /// the device harness, where exactly that cost a debugging cycle: the only way to learn
  /// nothing had been presented was to read logcat.
  ///
  /// Returns false if nothing was presented.
  ///
  /// Omit [flowId] for the app's default flow.
  static Future<bool> presentOnboarding([String? flowId]) async {
    final shown =
        await _channel.invokeMethod<bool>('presentOnboarding', {'flowId': flowId});
    return shown ?? false;
  }

  /// Present the onboarding flow answering a placement name, for this user.
  /// Returns false when no flow answers the name.
  static Future<bool> presentOnboardingByPlacement(String placement) async {
    final shown = await _channel.invokeMethod<bool>('presentOnboardingByPlacement', {'placement': placement});
    return shown ?? false;
  }

  /// Whether the SDK has finished configuring — the condition `onReady` fires on.
  ///
  /// [presentOnboarding] returns false both when a flow does not exist and when the SDK is
  /// not up yet, and on a COLD FIRST LAUNCH that second window is long: ~3s on an iPhone
  /// simulator, ~20-25s on a Pixel-class emulator, 103s once on a bad network. One boolean cannot
  /// say both, so check this before deciding whether to retry or to treat the flow as missing.
  ///
  /// ⚠️ NOT "the remote config has arrived": the remote fetch is STARTED by configure and not
  /// awaited, so a flow that exists only server-side can still be absent just after this turns
  /// true; `remoteConfig.onChanged` is what fires for fetched values.
  static Future<bool> isReady() async {
    final ready = await _channel.invokeMethod<bool>('isReady');
    return ready ?? false;
  }

  /// Get a remote config value by key.
  static Future<dynamic> getRemoteConfig(String key) async {
    return await _channel.invokeMethod('getRemoteConfig', {'key': key});
  }

  /// Check if a feature flag is enabled.
  static Future<bool> isFeatureEnabled(String flag) async {
    final result =
        await _channel.invokeMethod<bool>('isFeatureEnabled', {'flag': flag});
    return result ?? false;
  }

  /// Get the variant assignment for an experiment.
  static Future<String?> getExperimentVariant(String experimentId) async {
    return await _channel.invokeMethod<String>(
        'getExperimentVariant', {'experimentId': experimentId});
  }

  /// Check if the user is in a specific variant.
  static Future<bool> isInVariant(
      String experimentId, String variantId) async {
    final result = await _channel.invokeMethod<bool>('isInVariant', {
      'experimentId': experimentId,
      'variantId': variantId,
    });
    return result ?? false;
  }

  /// Get experiment config value.
  static Future<dynamic> getExperimentConfig(
      String experimentId, String key) async {
    return await _channel.invokeMethod('getExperimentConfig', {
      'experimentId': experimentId,
      'key': key,
    });
  }

  /// Set push token. Registers with backend for direct push delivery.
  static Future<void> setPushToken(String token) async {
    await _channel.invokeMethod('setPushToken', {'token': token});
  }

  /// Report push permission status.
  static Future<void> setPushPermission(bool granted) async {
    await _channel.invokeMethod('setPushPermission', {'granted': granted});
  }

  /// Track push notification delivered.
  static Future<void> trackPushDelivered(String pushId) async {
    await _channel.invokeMethod('trackPushDelivered', {'pushId': pushId});
  }

  /// Track push notification tapped.
  static Future<void> trackPushTapped(String pushId, {String? action}) async {
    await _channel.invokeMethod('trackPushTapped', {
      'pushId': pushId,
      if (action != null) 'action': action,
    });
  }

  /// Set analytics consent.
  static Future<void> setConsent({required bool analytics}) async {
    await _channel.invokeMethod('setConsent', {'analytics': analytics});
  }

  /// Register a callback that fires once the bootstrap has succeeded or failed
  /// and the modules are ready (at once if that has already happened). The
  /// cached and bundled config are applied first; the remote config fetch is
  /// started but not awaited — use `remoteConfig.onChanged` for fresh values.
  static Future<void> onReady(void Function() callback) async {
    final result = await _channel.invokeMethod<bool>('onReady');
    if (result == true) callback();
  }

  // MARK: - v0.3: Web Entitlements

  /// Get the current web subscription entitlement.
  static Future<WebEntitlement?> get webEntitlement async {
    final data = await _channel.invokeMethod<Map>('getWebEntitlement');
    if (data == null) return null;
    return WebEntitlement.fromMap(Map<String, dynamic>.from(data));
  }

  /// Listen for web entitlement changes.
  static Stream<WebEntitlement?> get onWebEntitlementChanged {
    return _webEntitlementChannel.receiveBroadcastStream().map((data) {
      if (data == null) return null;
      return WebEntitlement.fromMap(Map<String, dynamic>.from(data as Map));
    });
  }

  // MARK: - v0.3: Deferred Deep Links

  /// Check for a deferred deep link on first launch.
  static Future<DeferredDeepLink?> checkDeferredDeepLink() async {
    final data = await _channel.invokeMethod<Map>('checkDeferredDeepLink');
    if (data == null) return null;
    return DeferredDeepLink.fromMap(Map<String, dynamic>.from(data));
  }

  // MARK: - v1.0 Module Namespaces

  /// Push notification module.
  static final push = AppDNAPushModule._(_channel);

  /// Onboarding module.
  static final onboarding = AppDNAOnboardingModule._(_channel);

  /// Paywall module.
  static final paywall = AppDNAPaywallModule._(_channel);

  /// Remote config module.
  static final remoteConfig = AppDNARemoteConfigModule._(_channel);

  /// Feature flags module.
  static final features = AppDNAFeaturesModule._(_channel);

  /// Experiments module.
  static final experiments = AppDNAExperimentsModule._(_channel);

  /// In-app messages module.
  static final inAppMessages = AppDNAInAppMessagesModule._(_channel);

  /// Surveys module.
  static final surveys = AppDNASurveysModule._(_channel);

  /// Deep links module.
  static final deepLinks = AppDNADeepLinksModule._(_channel);

  /// Screen (server-driven UI) module.
  static final screen = AppDNAScreenModule._(_channel);

  /// Billing module.
  static AppDNABilling billing = AppDNABilling();

  // MARK: - Lifecycle

  /// Shut down the native SDK and release resources, on both platforms (it calls the native
  /// `AppDNA.shutdown()` on iOS and Android). It makes one last attempt to upload the queued events; events
  /// it cannot send stay on the device and are sent after the next [configure] (Android also hands them to a
  /// background upload once that attempt has finished). Call [configure] again before using the SDK.
  static Future<void> shutdown() async {
    await _channel.invokeMethod('shutdown');
  }

  /// Get the native SDK version string (e.g. iOS "1.0.61" or Android "1.0.33").
  static Future<String> getSdkVersion() async {
    final version = await _channel.invokeMethod<String>('getSdkVersion');
    return version ?? 'unknown';
  }

  // MARK: - lifecycle / core (full native parity)

  /// Android: schedules the SDK's periodic config refresh (WorkManager). Call it once, after `configure`.
  ///
  /// iOS: registers the background event upload. Apple documents that this happens before the app finishes launching,
  /// and Dart runs later, so call `AppDNA.registerBackgroundTasks()` in your `AppDelegate` instead. If iOS does not accept
  /// the registration, the SDK logs why and nothing else changes.
  static Future<void> registerBackgroundTasks() async {
    await _channel.invokeMethod('registerBackgroundTasks');
  }

  /// Whether analytics consent is currently granted.
  static Future<bool> isConsentGranted() async {
    final granted = await _channel.invokeMethod<bool>('isConsentGranted');
    return granted ?? false;
  }

  /// Emit a comprehensive SDK health report and return it as a string. Both
  /// platforms return the report (and also print it to the console) — iOS
  /// `diagnose()` was made `-> String` for parity with Android.
  static Future<String?> diagnose() async {
    return await _channel.invokeMethod<String>('diagnose');
  }

  /// Get the identified user's traits (empty map if none / not identified).
  static Future<Map<String, dynamic>> getUserTraits() async {
    final data = await _channel.invokeMethod<Map>('getUserTraits');
    return data == null ? {} : Map<String, dynamic>.from(data);
  }

  /// App-defined session data (a key/value store scoped to the
  /// SDK session). Values must be StandardMessageCodec-serializable.
  static Future<void> setSessionData(String key, Object value) async {
    await _channel.invokeMethod('setSessionData', {'key': key, 'value': value});
  }

  /// Retrieve a session-data value by key (null if unset).
  static Future<dynamic> getSessionData(String key) async {
    return await _channel.invokeMethod('getSessionData', {'key': key});
  }

  /// Clear all app-defined session data.
  static Future<void> clearSessionData() async {
    await _channel.invokeMethod('clearSessionData');
  }

  /// Force a forced-theme override. Valid values: `'light'`, `'dark'`,
  /// `'system'`, or `null` to follow the system. **Android-only** — a
  /// documented no-op on iOS.
  static Future<void> setForcedTheme(String? theme) async {
    await _channel.invokeMethod('setForcedTheme', {'theme': theme});
  }

  /// Read the current forced-theme override (`'light'`/`'dark'`/`'system'`),
  /// or `null` when following the system. **Android-only** — always returns
  /// `null` on iOS.
  static Future<String?> getForcedTheme() async {
    return await _channel.invokeMethod<String>('getForcedTheme');
  }

  /// Register a delegate notified when the SDK runs degraded
  /// (`onInitDegraded`) — for example, when the bootstrap fails and the SDK is
  /// ready on cached config. iOS and Android; a degradation that happened
  /// before the delegate was registered is delivered when it is registered.
  /// Pass `null` to clear.
  static void setInitDelegate(AppDNAInitDelegate? delegate) {
    _initDelegate = delegate;
    _initSub?.cancel();
    _initSub = null;
    if (delegate == null) return;
    _initSub = _initChannel.receiveBroadcastStream().listen((raw) {
      if (raw is! Map) return;
      final type = raw['type'] as String?;
      final args =
          (raw['args'] as Map?)?.cast<String, dynamic>() ?? <String, dynamic>{};
      if (type == 'onInitDegraded') {
        _initDelegate?.onInitDegraded(
          (args['error'] as Map?)?.cast<String, dynamic>() ??
              <String, dynamic>{},
        );
      }
    });
  }

  /// The last init error captured during `configure()` as a `{message, type}`
  /// map, or `null` if init succeeded (or the failed bootstrap has since been
  /// retried successfully). iOS and Android.
  static Future<Map<String, dynamic>?> lastInitError() async {
    final data = await _channel.invokeMethod<Map>('getLastInitError');
    return data == null ? null : Map<String, dynamic>.from(data);
  }

  /// The app's brand accent colour as a hex string (e.g. `#6366F1`), or `null`
  /// until the brand config has loaded. Read-only value on BOTH platforms
  /// (iOS `AppDNA.brandAccentHex` / Android `AppDNA.brandAccentHex`).
  static Future<String?> brandAccentHex() async {
    return await _channel.invokeMethod<String>('getBrandAccentHex');
  }

  /// The current backend-driven SDK runtime lock as a `{reason, locked_at}`
  /// map, or `null` when the SDK is active (not locked). Pollable read on BOTH
  /// platforms (iOS `BootstrapRuntimeLock {reason, locked_at}` / Android
  /// `Pair<String,String>` = `(reason, locked_at)`). This is the
  /// synchronous pollable read; the transition-callback equivalent is
  /// [setLifecycleDelegate]'s `onSdkRuntimeLocked` — both exist by design.
  static Future<Map<String, dynamic>?> runtimeLock() async {
    final data = await _channel.invokeMethod<Map>('getRuntimeLock');
    return data == null ? null : Map<String, dynamic>.from(data);
  }

  /// The current config bundle version reported on events, or `null` if unknown.
  /// **Android-only** — returns `null` on iOS, whose `currentBundleVersion` is
  /// declared `internal` and is therefore not accessible cross-module from the
  /// plugin.
  static Future<int?> currentBundleVersion() async {
    return await _channel.invokeMethod<int>('getCurrentBundleVersion');
  }

  /// The host-supplied notification small-icon drawable resource id (`0` means
  /// unset → the SDK falls back to manifest meta-data then the app icon), or
  /// `null` on iOS. **Android-only** — returns `null` on iOS.
  ///
  /// Practical caveat: the paired [AppDNAOptions.notificationIcon] setter takes
  /// an Android drawable resource id (an `int` from `R.drawable.*`), which a
  /// pure-Dart host generally cannot produce — it is only meaningful when a
  /// native Android layer supplies the id. The option pass-through and this
  /// read are bridged regardless, to keep the full surface (not dropped).
  static Future<int?> notificationIcon() async {
    return await _channel.invokeMethod<int>('getNotificationIcon');
  }

  /// Register a delegate notified when the backend locks or unlocks
  /// the SDK runtime (e.g. billing overdue, org cancelled). Fires once per
  /// state transition on BOTH platforms. Pass `null` to clear the current
  /// delegate and stop listening.
  static void setLifecycleDelegate(AppDNALifecycleDelegate? delegate) {
    _lifecycleDelegate = delegate;
    _lifecycleSub?.cancel();
    _lifecycleSub = null;
    if (delegate == null) return;
    _lifecycleSub = _lifecycleChannel.receiveBroadcastStream().listen((raw) {
      if (raw is! Map) return;
      final type = raw['type'] as String?;
      final args =
          (raw['args'] as Map?)?.cast<String, dynamic>() ?? <String, dynamic>{};
      final d = _lifecycleDelegate;
      if (d == null || type == null) return;
      switch (type) {
        case 'onSdkRuntimeLocked':
          // lockedAt is an ISO-8601 string (raw for cross-platform parity —
          // matches the native Android/iOS emit type; host parses if needed).
          d.onSdkRuntimeLocked(
            args['reason'] as String? ?? '',
            args['lockedAt'] as String? ?? '',
          );
          break;
        case 'onSdkRuntimeUnlocked':
          d.onSdkRuntimeUnlocked();
          break;
        // Every event the native SDK tracks. Properties arrive as the native map; the
        // wrapper casts and forwards, nothing more.
        case 'onEventTracked':
          d.onEventTracked(
            args['name'] as String? ?? '',
            (args['properties'] as Map?)?.cast<String, dynamic>() ??
                <String, dynamic>{},
          );
          break;
        default:
          break;
      }
    });
  }

  // MARK: - events

  /// Feed the current screen name so subsequent events carry `context.screen`
  /// (zero-code screen attribution). **Android-only** — a no-op on iOS.
  static Future<void> notifyScreenAppeared(String screenName) async {
    await _channel.invokeMethod('notifyScreenAppeared', {'screenName': screenName});
  }

  // MARK: - config

  /// Force an immediate remote-config refresh from the backend.
  static Future<void> forceRefreshConfig() async {
    await _channel.invokeMethod('forceRefreshConfig');
  }

  /// The applied config version for debugging. Pass a [flowId] to scope to a
  /// specific onboarding flow. Returns `null` when no config is applied yet.
  static Future<int?> debugAppliedConfigVersion({String? flowId}) async {
    final v = await _channel.invokeMethod<int>(
        'debugAppliedConfigVersion', {'flowId': flowId});
    return v;
  }

  // MARK: - paywall

  /// Present a paywall by placement — the SDK auto-selects the best audience
  /// match. Real on Android; on iOS this routes to the placement-based
  /// `presentPaywall` overload.
  /// Returns false if no paywall matched the placement (or the SDK could not present one) — see
  /// [presentPaywall] for why discarding this answer was a bug.
  static Future<bool> presentPaywallByPlacement(String placement,
      {PaywallContext? context}) async {
    final shown = await _channel.invokeMethod<bool>('presentPaywallByPlacement', {
      'placement': placement,
      'context': context?.toMap(),
    });
    return shown ?? false;
  }

  /// Shorthand to present a paywall by ID over the current top screen.
  /// Returns false if nothing was presented — see [presentPaywall].
  static Future<bool> showPaywall(String id) async {
    final shown = await _channel.invokeMethod<bool>('showPaywall', {'id': id});
    return shown ?? false;
  }

  /// Suppress the next auto-dismiss that would otherwise fire after a restore
  /// completes (so the host can present its own post-restore UX).
  static Future<void> skipNextAutoDismissOnRestore(bool value) async {
    await _channel
        .invokeMethod('skipNextAutoDismissOnRestore', {'value': value});
  }

  // MARK: - surveys

  /// Shorthand to present a survey by ID.
  static Future<void> showSurvey(String id) async {
    await _channel.invokeMethod('showSurvey', {'id': id});
  }
}

/// Delegate notified when the SDK runs in a degraded state
/// (e.g. a failed bootstrap, Firebase unavailable). iOS and Android. Register
/// via [AppDNA.setInitDelegate].
abstract class AppDNAInitDelegate {
  /// Called with a `{message, type}` map describing the degraded-init reason.
  void onInitDegraded(Map<String, dynamic> error);
}

// MARK: - Module Namespace Classes (v1.0)
//
// Each module that owns a delegate listens on a dedicated EventChannel under
// `com.appdna.sdk/events/<name>`. Native (iOS Swift + Android Kotlin) sinks
// emit a `{ type: <delegateMethodName>, args: { ... } }` envelope. Dart
// dispatches each envelope to the typed delegate method on the
// customer-set delegate. Unknown `type` values are ignored silently so new
// native events ship without forcing a Flutter package bump.

/// Push notification module namespace.
class AppDNAPushModule {
  final MethodChannel _channel;
  AppDNAPushDelegate? _delegate;
  StreamSubscription? _eventSub;
  static const _events = EventChannel('com.appdna.sdk/events/push');

  AppDNAPushModule._(this._channel);

  Future<void> setToken(String token) =>
      _channel.invokeMethod('setPushToken', {'token': token});
  Future<void> setPermission(bool granted) =>
      _channel.invokeMethod('setPushPermission', {'granted': granted});
  Future<void> trackDelivered(String pushId) =>
      _channel.invokeMethod('trackPushDelivered', {'pushId': pushId});
  Future<void> trackTapped(String pushId, {String? action}) =>
      _channel.invokeMethod('trackPushTapped',
          {'pushId': pushId, if (action != null) 'action': action});

  /// Request push notification permission from the OS.
  Future<bool> requestPermission() async {
    final result = await _channel.invokeMethod<bool>('requestPushPermission');
    return result ?? false;
  }

  /// Get the current push token.
  Future<String?> getToken() => _channel.invokeMethod<String>('getPushToken');

  /// Whether [data] is an AppDNA push — it carries the `appdna: "1"` marker the
  /// server adds. Use it in your own push handling (e.g. `firebase_messaging`)
  /// to leave AppDNA pushes to AppDNA. The check runs in the native SDK.
  Future<bool> isAppDNAMessage(Map<String, dynamic> data) async {
    final result = await _channel
        .invokeMethod<bool>('push.isAppDNAMessage', {'data': data});
    return result ?? false;
  }

  /// Forward a received push (e.g. `FirebaseMessaging.onMessage`'s
  /// `message.data`). For an AppDNA push the SDK tracks delivery once and
  /// fires `onPushReceived`; it displays nothing — your app owns display —
  /// unless [setSdkDisplaysForwardedMessages] is on (Android). Returns
  /// `false`, doing nothing, for any other push.
  Future<bool> handleMessage(Map<String, dynamic> data) async {
    final result = await _channel
        .invokeMethod<bool>('push.handleMessageData', {'data': data});
    return result ?? false;
  }

  /// Android: let the SDK display every AppDNA push you forward with
  /// [handleMessage], so AppDNA can send this device data-only messages and
  /// the device can confirm each delivery, also in the background. Turn it on
  /// only when you forward EVERY message, including from your background
  /// message handler: a data-only message you do not forward is never shown.
  /// Then do not display AppDNA pushes yourself. Stored on the device. Does
  /// nothing on iOS.
  Future<void> setSdkDisplaysForwardedMessages(bool enabled) => _channel
      .invokeMethod<void>('push.setSdkDisplaysForwardedMessages', {'enabled': enabled});

  /// Forward a notification tap (e.g. `FirebaseMessaging.onMessageOpenedApp`'s
  /// `message.data`, and [actionId] when an action button was tapped). For an
  /// AppDNA push the SDK tracks the tap once, fires `onPushTapped` and routes
  /// the push's action. Returns `false`, doing nothing, for any other push.
  Future<bool> handleTap(Map<String, dynamic> data, {String? actionId}) async {
    final result = await _channel.invokeMethod<bool>('push.handleTap', {
      'data': data,
      if (actionId != null) 'actionId': actionId,
    });
    return result ?? false;
  }

  /// Set a delegate to receive push notification callbacks.
  /// Pass `null` to clear the current delegate and stop listening.
  void setDelegate(AppDNAPushDelegate? delegate) {
    _delegate = delegate;
    _eventSub?.cancel();
    _eventSub = null;
    if (delegate == null) return;
    _eventSub = _events.receiveBroadcastStream().listen(_dispatch);
  }

  /// The `notification` map a push delegate receives, with REAL Dart types. The channel delivers
  /// nested maps as `Map<Object?, Object?>` and lists as `List<Object?>`, and `.cast()` is a lazy
  /// view, so a host reading `notification['actions'] as List<Map<String, dynamic>>` used to throw.
  /// Here `data` / `action` are `Map<String, dynamic>` and `actions` (present only when the push has
  /// buttons) is a `List<Map<String, dynamic>>`.
  static Map<String, dynamic> _notificationFromChannel(Object? raw) {
    if (raw is! Map) return <String, dynamic>{};
    final out = Map<String, dynamic>.from(raw);
    for (final key in const ['data', 'action']) {
      final v = out[key];
      if (v is Map) out[key] = Map<String, dynamic>.from(v);
    }
    final actions = out['actions'];
    if (actions is List) {
      out['actions'] = List<Map<String, dynamic>>.from(
        actions.whereType<Map>().map((a) => Map<String, dynamic>.from(a)),
      );
    }
    return out;
  }

  void _dispatch(dynamic raw) {
    if (raw is! Map) return;
    final type = raw['type'] as String?;
    final args =
        (raw['args'] as Map?)?.cast<String, dynamic>() ?? <String, dynamic>{};
    final d = _delegate;
    if (d == null || type == null) return;
    switch (type) {
      case 'onPushTokenRegistered':
        d.onPushTokenRegistered(args['token'] as String? ?? '');
        break;
      case 'onPushReceived':
        d.onPushReceived(
          _notificationFromChannel(args['notification']),
          args['inForeground'] as bool? ?? false,
        );
        break;
      case 'onPushTapped':
        d.onPushTapped(
          _notificationFromChannel(args['notification']),
          args['actionId'] as String?,
        );
        break;
      default:
        // Unknown event — forward-compat with future native methods.
        break;
    }
  }
}

/// Onboarding module namespace.
class AppDNAOnboardingModule {
  final MethodChannel _channel;
  AppDNAOnboardingDelegate? _delegate;
  StreamSubscription? _eventSub;
  static const _events = EventChannel('com.appdna.sdk/events/onboarding');

  AppDNAOnboardingModule._(this._channel);

  /// Present the flow answering a placement name. Returns false when none does.
  Future<bool> presentByPlacement(String placement) =>
      AppDNA.presentOnboardingByPlacement(placement);

  /// Present an onboarding flow, or the app's default flow when [flowId] is null. Returns false
  /// if nothing was presented — see [AppDNA.presentOnboarding] for why discarding this answer was
  /// a bug. The id is a required positional because Dart cannot combine an optional positional
  /// with the named [context]; with no context, `AppDNA.presentOnboarding()` takes no argument.
  Future<bool> present(String? flowId, {OnboardingContext? context}) async {
    final shown = await _channel.invokeMethod<bool>('presentOnboarding', {
      'flowId': flowId,
      if (context != null) 'context': context.toMap(),
    });
    return shown ?? false;
  }

  /// Set a delegate to receive onboarding lifecycle callbacks.
  /// Pass `null` to clear the current delegate and stop listening.
  void setDelegate(AppDNAOnboardingDelegate? delegate) {
    _delegate = delegate;
    _eventSub?.cancel();
    _eventSub = null;
    if (delegate == null) return;
    _eventSub = _events.receiveBroadcastStream().listen(_dispatch);
  }

  void _dispatch(dynamic raw) {
    if (raw is! Map) return;
    final type = raw['type'] as String?;
    final args =
        (raw['args'] as Map?)?.cast<String, dynamic>() ?? <String, dynamic>{};
    final d = _delegate;
    if (d == null || type == null) return;
    switch (type) {
      case 'onOnboardingStarted':
        d.onOnboardingStarted(args['flowId'] as String? ?? '');
        break;
      case 'onOnboardingStepChanged':
        d.onOnboardingStepChanged(
          args['flowId'] as String? ?? '',
          args['stepId'] as String? ?? '',
          (args['stepIndex'] as num?)?.toInt() ?? 0,
          (args['totalSteps'] as num?)?.toInt() ?? 0,
        );
        break;
      case 'onOnboardingCompleted':
        d.onOnboardingCompleted(
          args['flowId'] as String? ?? '',
          (args['responses'] as Map?)?.cast<String, dynamic>() ??
              <String, dynamic>{},
        );
        break;
      case 'onOnboardingDismissed':
        d.onOnboardingDismissed(
          args['flowId'] as String? ?? '',
          (args['atStep'] as num?)?.toInt() ?? 0,
        );
        break;
      case 'onPermissionResult':
        d.onPermissionResult(
          args['flowId'] as String? ?? '',
          args['stepId'] as String? ?? '',
          args['permissionType'] as String? ?? '',
          args['granted'] as bool? ?? false,
        );
        break;
      default:
        break;
    }
  }
}

/// Paywall module namespace.
class AppDNAPaywallModule {
  final MethodChannel _channel;
  AppDNAPaywallDelegate? _delegate;
  StreamSubscription? _eventSub;
  static const _events = EventChannel('com.appdna.sdk/events/paywall');

  AppDNAPaywallModule._(this._channel);

  /// Present a paywall by id. Returns false if nothing was presented (the id is
  /// not in the published config, the SDK is unconfigured, or it is runtime-locked).
  ///
  /// 🔴 This is the facade the docs point hosts to, and it USED TO RETURN `Future<void>` —
  /// discarding the Bool the plugin already returns. `await AppDNA.paywall.present('typo_id')`
  /// completed cheerfully with no paywall shown. The top-level `AppDNA.presentPaywall` was fixed
  /// and this module facade was missed.
  Future<bool> present(String id, {PaywallContext? context}) async {
    final shown = await _channel.invokeMethod<bool>(
        'presentPaywall', {'id': id, 'context': context?.toMap()});
    return shown ?? false;
  }

  /// Set a delegate to receive paywall lifecycle callbacks.
  /// Pass `null` to clear the current delegate and stop listening.
  void setDelegate(AppDNAPaywallDelegate? delegate) {
    _delegate = delegate;
    _eventSub?.cancel();
    _eventSub = null;
    if (delegate == null) return;
    _eventSub = _events.receiveBroadcastStream().listen(_dispatch);
  }

  void _dispatch(dynamic raw) {
    if (raw is! Map) return;
    final type = raw['type'] as String?;
    final args =
        (raw['args'] as Map?)?.cast<String, dynamic>() ?? <String, dynamic>{};
    final d = _delegate;
    if (d == null || type == null) return;
    switch (type) {
      case 'onPaywallPresented':
        d.onPaywallPresented(args['paywallId'] as String? ?? '');
        break;
      case 'onPaywallAction':
        d.onPaywallAction(
          args['paywallId'] as String? ?? '',
          args['action'] as String? ?? '',
        );
        break;
      case 'onPaywallPurchaseStarted':
        d.onPaywallPurchaseStarted(
          args['paywallId'] as String? ?? '',
          args['productId'] as String? ?? '',
        );
        break;
      case 'onPaywallPurchaseCompleted':
        d.onPaywallPurchaseCompleted(
          args['paywallId'] as String? ?? '',
          args['productId'] as String? ?? '',
          (args['transaction'] as Map?)?.cast<String, dynamic>() ??
              <String, dynamic>{},
        );
        break;
      case 'onPaywallPurchaseFailed':
        // 🔴 FLUTTER DID NOT COMPILE. This passed TWO arguments to a FOUR-parameter delegate.
        //
        // `onPaywallPurchaseFailed` gained `errorType` + `productId` when the RN wrapper was found to
        // be ERASING them (it overrode the narrower overload, so the callback still fired while the
        // two values vanished). The delegate is CODEGEN'D from the IR, so it grew the two parameters
        // immediately — and RN's dispatcher was updated to pass them. This one, hand-written, was not.
        //
        // Dart is not TypeScript: `Too few positional arguments: 4 required, 2 given` is a COMPILE
        // ERROR, so `flutter analyze` and `flutter test` were both red — on a branch where nothing
        // said so, because the Flutter CI job only triggers on `packages/appdna-sdk-flutter/**` and
        // the change that broke it lived in `src/lib/sdk-delegates/`. A codegen source outside a
        // package's path filter can break that package with nothing to notice.
        d.onPaywallPurchaseFailed(
          args['paywallId'] as String? ?? '',
          // Generated delegate types this as `Object`; native sends either a
          // map ({ message, type }) or a raw string. Pass through verbatim.
          args['error'] ?? const <String, dynamic>{},
          // The stable discriminator — a host cannot introspect `error` across the bridge, so without
          // this it cannot tell a user cancel from a declined card from a dead network.
          args['errorType'] as String? ?? 'unknown',
          // Null only when no product was ever selected. A paywall selling two plans must say WHICH.
          args['productId'] as String?,
        );
        break;
      case 'onPaywallRestoreStarted':
        d.onPaywallRestoreStarted(args['paywallId'] as String? ?? '');
        break;
      case 'onPaywallRestoreCompleted':
        d.onPaywallRestoreCompleted(
          args['paywallId'] as String? ?? '',
          (args['restoredProductIds'] as List?)
                  ?.map((e) => e.toString())
                  .toList() ??
              const <String>[],
        );
        break;
      case 'onPaywallRestoreFailed':
        d.onPaywallRestoreFailed(
          args['paywallId'] as String? ?? '',
          args['error'] ?? const <String, dynamic>{},
        );
        break;
      case 'onPaywallDismissed':
        d.onPaywallDismissed(args['paywallId'] as String? ?? '');
        break;
      case 'onPaywallBack':
        d.onPaywallBack(args['paywallId'] as String? ?? '');
        break;
      // Post-purchase observe hooks.
      case 'onPostPurchaseDeepLink':
        d.onPostPurchaseDeepLink(
          args['paywallId'] as String? ?? '',
          args['url'] as String? ?? '',
        );
        break;
      case 'onPostPurchaseNextStep':
        d.onPostPurchaseNextStep(args['paywallId'] as String? ?? '');
        break;
      // NOTE: onPromoCodeSubmit is a veto — it flows through the sync_callbacks
      // channel (see AppDNA._handleSyncCallback), NOT this observe channel.
      default:
        break;
    }
  }
}

/// Remote config module namespace.
class AppDNARemoteConfigModule {
  final MethodChannel _channel;
  // A dedicated observe-only EventChannel. Native emits on it
  // when remote config changes (iOS `remoteConfig.onChanged` /
  // Android `remoteConfig.onChanged`). The old wiring set a handler on the MAIN
  // channel — which native never invoked AND which clobbered any other main
  // handler (incl. features.onChanged). Neither fired.
  static const _events = EventChannel('com.appdna.sdk/events/remote_config');
  StreamSubscription? _onChangedSub;
  AppDNARemoteConfigModule._(this._channel);

  Future<dynamic> get(String key) =>
      _channel.invokeMethod('getRemoteConfig', {'key': key});
  Future<void> refresh() => _channel.invokeMethod('refreshConfig');

  /// Get all remote config values as a map.
  Future<Map<String, dynamic>> getAll() async {
    final data = await _channel.invokeMethod<Map>('getAllRemoteConfig');
    if (data != null) {
      return Map<String, dynamic>.from(data);
    }
    return {};
  }

  /// Register a callback to be notified when remote config values change.
  /// Replaces any previously-registered callback.
  void onChanged(void Function() callback) {
    _onChangedSub?.cancel();
    _onChangedSub =
        _events.receiveBroadcastStream().listen((_) => callback());
  }
}

/// Feature flags module namespace.
class AppDNAFeaturesModule {
  final MethodChannel _channel;
  // Dedicated observe-only EventChannel (see remote-config note).
  static const _events = EventChannel('com.appdna.sdk/events/features');
  StreamSubscription? _onChangedSub;
  AppDNAFeaturesModule._(this._channel);

  Future<bool> isEnabled(String flag) async {
    final result =
        await _channel.invokeMethod<bool>('isFeatureEnabled', {'flag': flag});
    return result ?? false;
  }

  /// Get the variant value for a feature flag (for multi-variate flags).
  Future<dynamic> getVariant(String flag) async {
    return await _channel.invokeMethod('getFeatureVariant', {'flag': flag});
  }

  /// Register a callback to be notified when feature flags change.
  /// Replaces any previously-registered callback.
  void onChanged(void Function() callback) {
    _onChangedSub?.cancel();
    _onChangedSub =
        _events.receiveBroadcastStream().listen((_) => callback());
  }
}

/// Experiments module namespace.
class AppDNAExperimentsModule {
  final MethodChannel _channel;
  AppDNAExperimentsModule._(this._channel);

  Future<String?> getVariant(String experimentId) =>
      _channel.invokeMethod<String>(
          'getExperimentVariant', {'experimentId': experimentId});
  Future<bool> isInVariant(String experimentId, String variantId) async {
    final result = await _channel.invokeMethod<bool>('isInVariant',
        {'experimentId': experimentId, 'variantId': variantId});
    return result ?? false;
  }

  /// Get all experiment exposures for the current user.
  Future<List<Map<String, dynamic>>> getExposures() async {
    final data = await _channel.invokeMethod<List>('getExperimentExposures');
    if (data != null) {
      return data.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    }
    return [];
  }
}

/// In-app messages module namespace.
class AppDNAInAppMessagesModule {
  final MethodChannel _channel;
  AppDNAInAppMessageDelegate? _delegate;
  StreamSubscription? _eventSub;
  static const _events = EventChannel('com.appdna.sdk/events/in_app_message');

  AppDNAInAppMessagesModule._(this._channel);

  Future<void> suppressDisplay(bool suppress) =>
      _channel.invokeMethod('suppressMessages', {'suppress': suppress});

  /// Set a delegate to receive in-app message lifecycle callbacks.
  /// Pass `null` to clear the current delegate and stop listening.
  void setDelegate(AppDNAInAppMessageDelegate? delegate) {
    _delegate = delegate;
    _eventSub?.cancel();
    _eventSub = null;
    if (delegate == null) return;
    _eventSub = _events.receiveBroadcastStream().listen(_dispatch);
  }

  void _dispatch(dynamic raw) {
    if (raw is! Map) return;
    final type = raw['type'] as String?;
    final args =
        (raw['args'] as Map?)?.cast<String, dynamic>() ?? <String, dynamic>{};
    final d = _delegate;
    if (d == null || type == null) return;
    switch (type) {
      case 'onMessageShown':
        final messageId = args['messageId'] as String? ?? '';
        final trigger = args['trigger'] as String? ?? '';
        d.onMessageShown(messageId, trigger);
        // Non-breaking shim: 1.0.5 hosts that overrode onMessagePresented still fire.
        // ignore: deprecated_member_use_from_same_package
        d.onMessagePresented(messageId);
        break;
      case 'onMessageAction':
        d.onMessageAction(
          args['messageId'] as String? ?? '',
          args['action'] as String? ?? '',
          (args['data'] as Map?)?.cast<String, dynamic>(),
        );
        break;
      case 'onMessageDismissed':
        d.onMessageDismissed(args['messageId'] as String? ?? '');
        break;
      // NOTE: shouldShowMessage is a veto — it flows through the sync_callbacks
      // channel (AppDNA._handleSyncCallback), NOT this observe channel. Invoking
      // it here too would run a side-effecting host predicate twice.
      default:
        break;
    }
  }
}

/// Surveys module namespace.
class AppDNASurveysModule {
  final MethodChannel _channel;
  AppDNASurveyDelegate? _delegate;
  StreamSubscription? _eventSub;
  static const _events = EventChannel('com.appdna.sdk/events/survey');

  AppDNASurveysModule._(this._channel);

  Future<void> present(String surveyId) =>
      _channel.invokeMethod('presentSurvey', {'surveyId': surveyId});

  /// Present the survey answering a placement name. Returns false when none does.
  Future<bool> presentByPlacement(String placement) async {
    final shown = await _channel.invokeMethod<bool>('presentSurveyByPlacement', {'placement': placement});
    return shown ?? false;
  }

  /// Set a delegate to receive survey lifecycle callbacks.
  /// Pass `null` to clear the current delegate and stop listening.
  void setDelegate(AppDNASurveyDelegate? delegate) {
    _delegate = delegate;
    _eventSub?.cancel();
    _eventSub = null;
    if (delegate == null) return;
    _eventSub = _events.receiveBroadcastStream().listen(_dispatch);
  }

  void _dispatch(dynamic raw) {
    if (raw is! Map) return;
    final type = raw['type'] as String?;
    final args =
        (raw['args'] as Map?)?.cast<String, dynamic>() ?? <String, dynamic>{};
    final d = _delegate;
    if (d == null || type == null) return;
    switch (type) {
      case 'onSurveyPresented':
        d.onSurveyPresented(args['surveyId'] as String? ?? '');
        break;
      case 'onSurveyCompleted':
        final surveyId = args['surveyId'] as String? ?? '';
        final responses = (args['responses'] as List?)
                ?.map((e) => (e as Map).cast<String, dynamic>())
                .toList() ??
            <Map<String, dynamic>>[];
        d.onSurveyCompleted(surveyId, responses);
        // Non-breaking shim: 1.0.5 hosts that overrode onSurveySubmitted still fire
        // (with the first response, matching the old single-response shape).
        // ignore: deprecated_member_use_from_same_package
        d.onSurveySubmitted(
          surveyId,
          responses.isNotEmpty ? responses.first : <String, dynamic>{},
        );
        break;
      case 'onSurveyDismissed':
        d.onSurveyDismissed(args['surveyId'] as String? ?? '');
        break;
      default:
        break;
    }
  }
}

/// Deep links module namespace.
class AppDNADeepLinksModule {
  final MethodChannel _channel;
  AppDNADeepLinkDelegate? _delegate;
  StreamSubscription? _eventSub;
  static const _events = EventChannel('com.appdna.sdk/events/deep_link');

  AppDNADeepLinksModule._(this._channel);

  Future<void> handleURL(String url) =>
      _channel.invokeMethod('handleDeepLink', {'url': url});

  /// Resolve a location the user picked for an onboarding
  /// location field. Returns `null` when the field has no captured location.
  Future<LocationData?> getLocationData(String fieldId) async {
    final data = await _channel
        .invokeMethod<Map>('getLocationData', {'fieldId': fieldId});
    if (data == null) return null;
    return LocationData.fromMap(data);
  }

  /// Set a delegate to receive deep link callbacks.
  /// Pass `null` to clear the current delegate and stop listening.
  void setDelegate(AppDNADeepLinkDelegate? delegate) {
    _delegate = delegate;
    _eventSub?.cancel();
    _eventSub = null;
    if (delegate == null) return;
    _eventSub = _events.receiveBroadcastStream().listen(_dispatch);
  }

  void _dispatch(dynamic raw) {
    if (raw is! Map) return;
    final type = raw['type'] as String?;
    final args =
        (raw['args'] as Map?)?.cast<String, dynamic>() ?? <String, dynamic>{};
    final d = _delegate;
    if (d == null || type == null) return;
    switch (type) {
      case 'onDeepLinkReceived':
        d.onDeepLinkReceived(
          args['url'] as String? ?? '',
          (args['params'] as Map?)?.cast<String, dynamic>() ??
              <String, dynamic>{},
        );
        break;
      // NOTE: shouldOpen is a veto — it flows through the sync_callbacks channel
      // (AppDNA._handleSyncCallback), NOT this observe channel.
      default:
        break;
    }
  }
}

/// Server-driven screen module namespace.
/// Forwards `com.appdna.sdk/events/screen` envelopes to an
/// `AppDNAScreenDelegate`.
class AppDNAScreenModule {
  final MethodChannel _channel;
  AppDNAScreenDelegate? _delegate;
  StreamSubscription? _eventSub;
  static const _events = EventChannel('com.appdna.sdk/events/screen');

  AppDNAScreenModule._(this._channel);

  /// Present a server-driven screen by ID. The screen is rendered natively;
  /// lifecycle callbacks fire on the registered [AppDNAScreenDelegate].
  ///
  /// Returns false when there was no host surface to present from (no view controller on iOS, no
  /// foreground Activity on Android) — the SAME contract React Native has always had, and
  /// the narrow thing it can honestly promise: the two natives' `showScreen` return Void, so this
  /// is not "the screen was shown". The screen's own RESULT arrives on `onScreenDismissed`, which
  /// can be long after this call. Before this it returned `Future<void>`, so a Flutter host calling
  /// it with the app backgrounded got a cheerful completion and no screen.
  Future<bool> show(String screenId, {Map<String, dynamic>? context}) async {
    final shown = await _channel.invokeMethod<bool>('showScreen', {
      'screenId': screenId,
      if (context != null) 'context': context,
    });
    return shown ?? false;
  }

  /// Present a multi-screen flow by ID. The flow runs through its configured
  /// screens; the delegate's `onFlowCompleted` fires when finished or abandoned.
  ///
  /// Returns false when there was no host surface to present from — same contract as [show].
  Future<bool> showFlow(String flowId, {Map<String, dynamic>? context}) async {
    final shown = await _channel.invokeMethod<bool>('showScreenFlow', {
      'flowId': flowId,
      if (context != null) 'context': context,
    });
    return shown ?? false;
  }

  /// Dismiss the currently-presented screen, if any.
  Future<void> dismiss() {
    return _channel.invokeMethod('dismissScreen');
  }

  /// Enable navigation interception so the delegate's `onScreenAction` is
  /// consulted before the SDK applies its default routing for nav actions.
  Future<void> enableNavigationInterception() {
    return _channel.invokeMethod('enableScreenNavigationInterception');
  }

  /// Disable navigation interception. The SDK resumes applying default
  /// routing for all nav actions.
  Future<void> disableNavigationInterception() {
    return _channel.invokeMethod('disableScreenNavigationInterception');
  }

  /// Render a screen from raw JSON for debugging or design preview.
  /// Use during development only.
  ///
  /// Returns the preview result map, or `null` when the
  /// preview produced nothing. The two natives differ (reconciled here): iOS's
  /// `previewScreen(json:completion:)` yields a full `ScreenResult` (returned as
  /// a map: `screenId`/`dismissed`/`responses`/`lastAction`/`duration_ms`/`error`);
  /// Android's `previewScreen(json)` yields only a success `Bool`, surfaced as
  /// `{'success': <bool>}`.
  Future<Map<String, dynamic>?> preview(Map<String, dynamic> json) async {
    final data =
        await _channel.invokeMethod<Map>('previewScreen', {'json': json});
    if (data == null) return null;
    return Map<String, dynamic>.from(data);
  }

  /// Set a delegate to receive server-driven screen lifecycle callbacks.
  /// Pass `null` to clear the current delegate and stop listening.
  void setDelegate(AppDNAScreenDelegate? delegate) {
    _delegate = delegate;
    _eventSub?.cancel();
    _eventSub = null;
    if (delegate == null) return;
    _eventSub = _events.receiveBroadcastStream().listen(_dispatch);
  }

  void _dispatch(dynamic raw) {
    if (raw is! Map) return;
    final type = raw['type'] as String?;
    final args =
        (raw['args'] as Map?)?.cast<String, dynamic>() ?? <String, dynamic>{};
    final d = _delegate;
    if (d == null || type == null) return;
    switch (type) {
      case 'onScreenPresented':
        d.onScreenPresented(args['screenId'] as String? ?? '');
        break;
      case 'onScreenDismissed':
        d.onScreenDismissed(
          args['screenId'] as String? ?? '',
          (args['result'] as Map?)?.cast<String, dynamic>() ??
              <String, dynamic>{},
        );
        break;
      case 'onFlowCompleted':
        d.onFlowCompleted(
          args['flowId'] as String? ?? '',
          (args['result'] as Map?)?.cast<String, dynamic>() ??
              <String, dynamic>{},
        );
        break;
      // NOTE: onScreenAction is a veto — it flows through the sync_callbacks
      // channel (AppDNA._handleSyncCallback), NOT this observe channel. Invoking
      // it here too would run a side-effecting host predicate twice.
      default:
        break;
    }
  }
}

/// Context passed to onboarding flows.
class OnboardingContext {
  final String? source;
  final String? campaign;
  final String? referrer;
  final Map<String, dynamic>? userProperties;
  final Map<String, String>? experimentOverrides;

  const OnboardingContext({this.source, this.campaign, this.referrer, this.userProperties, this.experimentOverrides});

  Map<String, dynamic> toMap() => {
    if (source != null) 'source': source,
    if (campaign != null) 'campaign': campaign,
    if (referrer != null) 'referrer': referrer,
    if (userProperties != null) 'userProperties': userProperties,
    if (experimentOverrides != null) 'experimentOverrides': experimentOverrides,
  };
}
