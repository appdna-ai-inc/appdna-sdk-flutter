// sign_in_requested_forward_test.dart
//
// SPEC-571 (#2864) — the Dart half of `onSignInRequested`. A thin wrapper FORWARDS (ADR-001): the reply is decoded
// natively by core's `SignInRequest.decodeBridgeReply` (only a boolean true is true; the shared fixture
// delegate_contracts/sign_in_requested_reply_parse is asserted by the native bridge tests). This side proves the host's
// boolean reaches the channel unchanged with the call's arguments, and that a host which does not override the hook,
// or no delegate at all, answers false (the native core then opens the in-flow sign-in step or ends the flow).

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:appdna_sdk/appdna_sdk.dart';

class _Host extends AppDNAOnboardingDelegate {
  bool reply = false;
  final calls = <List<Object?>>[];

  @override
  Future<bool> onSignInRequested(String flowId, String stepId) async {
    calls.add([flowId, stepId]);
    return reply;
  }
}

class _Bare extends AppDNAOnboardingDelegate {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const mainChannel = MethodChannel('com.appdna.sdk/main');
  const onboardingEvents = MethodChannel('com.appdna.sdk/events/onboarding');
  const syncChannel = 'com.appdna.sdk/sync_callbacks';
  const codec = StandardMethodCodec();
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  setUp(() {
    messenger.setMockMethodCallHandler(mainChannel, (MethodCall call) async => null);
    // `setDelegate` subscribes to the onboarding event stream (listen / cancel).
    messenger.setMockMethodCallHandler(onboardingEvents, (MethodCall call) async => null);
  });

  tearDown(() {
    AppDNA.onboarding.setDelegate(null);
    messenger.setMockMethodCallHandler(mainChannel, null);
    messenger.setMockMethodCallHandler(onboardingEvents, null);
  });

  /// Deliver a native sync-callback and return the Dart side's decoded answer.
  Future<Object?> fire(String method, Map<String, Object?> args) async {
    final done = Completer<ByteData?>();
    await messenger.handlePlatformMessage(
      syncChannel,
      codec.encodeMethodCall(MethodCall(method, args)),
      (ByteData? data) => done.complete(data),
    );
    final data = await done.future;
    return data == null ? null : codec.decodeEnvelope(data);
  }

  const args = {'flowId': 'f1', 'stepId': 'welcome'};

  test('onSignInRequested forwards the host answer unchanged, with the call arguments', () async {
    await AppDNA.configure(apiKey: 'adn_test_fixture');
    final host = _Host();
    AppDNA.onboarding.setDelegate(host);
    host.reply = true;
    expect(await fire('onSignInRequested', args), isTrue);
    host.reply = false;
    expect(await fire('onSignInRequested', args), isFalse);
    expect(host.calls, [['f1', 'welcome'], ['f1', 'welcome']]);
  });

  test('a delegate that does not override onSignInRequested answers false', () async {
    await AppDNA.configure(apiKey: 'adn_test_fixture');
    AppDNA.onboarding.setDelegate(_Bare());
    expect(await fire('onSignInRequested', args), isFalse);
  });

  test('no delegate answers false', () async {
    await AppDNA.configure(apiKey: 'adn_test_fixture');
    AppDNA.onboarding.setDelegate(null);
    expect(await fire('onSignInRequested', args), isFalse);
  });
}
