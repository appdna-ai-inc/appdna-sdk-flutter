import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:appdna_sdk/appdna_sdk.dart';

/// The paywall's Back button reaches the Dart host as Back, not as a close.
///
/// Both native SDKs used to send a Back tap down the close's path, so a host saw one
/// `onPaywallDismissed` and could not tell Back from Close. Native now emits `onPaywallBack` first and
/// `onPaywallDismissed` after it (the paywall still leaves the screen). This wrapper only forwards, so
/// what it must prove is that the envelope native sends reaches the delegate's `onPaywallBack`, in
/// order, with its paywall id, and that a close still arrives as a close alone.
class _Recorder extends AppDNAPaywallDelegate {
  final seen = <String>[];
  @override
  void onPaywallBack(String paywallId) => seen.add('back:$paywallId');
  @override
  void onPaywallDismissed(String paywallId) => seen.add('dismissed:$paywallId');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const channelName = 'com.appdna.sdk/events/paywall';
  const channel = MethodChannel(channelName);
  const codec = StandardMethodCodec();

  setUp(() {
    messenger.setMockMethodCallHandler(channel, (MethodCall call) async => null);
  });

  tearDown(() {
    AppDNA.paywall.setDelegate(null);
    messenger.setMockMethodCallHandler(channel, null);
  });

  // The envelope both plugins send: `{type, args: {paywallId}}` (AppdnaPlugin.kt / AppdnaPlugin.swift).
  Future<void> emit(String type, String paywallId) async {
    await messenger.handlePlatformMessage(
      channelName,
      codec.encodeSuccessEnvelope({
        'type': type,
        'args': {'paywallId': paywallId},
      }),
      (_) {},
    );
    await Future<void>.delayed(Duration.zero);
  }

  test('onPaywallBack reaches the host, then onPaywallDismissed', () async {
    final rec = _Recorder();
    AppDNA.paywall.setDelegate(rec);
    await Future<void>.delayed(Duration.zero);

    await emit('onPaywallBack', 'pw_back');
    await emit('onPaywallDismissed', 'pw_back');

    expect(rec.seen, ['back:pw_back', 'dismissed:pw_back']);
  });

  test('a close is still a close: no onPaywallBack without the native Back event', () async {
    final rec = _Recorder();
    AppDNA.paywall.setDelegate(rec);
    await Future<void>.delayed(Duration.zero);

    await emit('onPaywallDismissed', 'pw_close');

    expect(rec.seen, ['dismissed:pw_close']);
  });
}
