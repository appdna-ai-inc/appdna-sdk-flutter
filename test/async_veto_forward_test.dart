// async_veto_forward_test.dart — #2765.
//
// The three host vetoes (`shouldOpen`, `shouldShowMessage`, `onScreenAction`) return `FutureOr<bool>`: a Flutter host
// can answer LATER (wait for a sign-in check), as a React Native host can, and an override that returns a plain `bool`
// keeps working. This drives the REAL sync-callback handler through the channel and reads the answer native receives.
// RED before #2765: the generated hook was typed `bool`, so a host could not write the async override below at all.

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:appdna_sdk/appdna_sdk.dart';

class _LaterLinks extends AppDNADeepLinkDelegate {
  final bool answer;
  _LaterLinks(this.answer);
  @override
  Future<bool> shouldOpen(String url, Map<String, dynamic> params) async {
    await Future<void>.delayed(const Duration(milliseconds: 20)); // a sign-in check
    return answer;
  }
}

class _SyncLinks extends AppDNADeepLinkDelegate {
  @override
  bool shouldOpen(String url, Map<String, dynamic> params) => false;
}

class _LaterMessages extends AppDNAInAppMessageDelegate {
  @override
  Future<bool> shouldShowMessage(String messageId) async => false;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const mainChannel = MethodChannel('com.appdna.sdk/main');
  const syncChannel = 'com.appdna.sdk/sync_callbacks';
  const codec = StandardMethodCodec();
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const eventChannels = ['com.appdna.sdk/events/deep_link', 'com.appdna.sdk/events/in_app_message', 'com.appdna.sdk/events/messages'];

  setUp(() {
    messenger.setMockMethodCallHandler(mainChannel, (MethodCall call) async => null);
    for (final c in eventChannels) {
      messenger.setMockMethodCallHandler(MethodChannel(c), (MethodCall call) async => null);
    }
  });
  tearDown(() {
    AppDNA.deepLinks.setDelegate(null);
    AppDNA.inAppMessages.setDelegate(null);
    messenger.setMockMethodCallHandler(mainChannel, null);
    for (final c in eventChannels) {
      messenger.setMockMethodCallHandler(MethodChannel(c), null);
    }
  });

  Future<Object?> fire(String method, Map<String, Object?> args) async {
    final done = Completer<ByteData?>();
    await messenger.handlePlatformMessage(syncChannel, codec.encodeMethodCall(MethodCall(method, args)), (d) => done.complete(d));
    final data = await done.future;
    return data == null ? null : codec.decodeEnvelope(data);
  }

  const link = {'url': 'myapp://settings', 'params': <String, Object?>{}};

  test('a Future<bool> shouldOpen is awaited: native receives the answer, both ways', () async {
    await AppDNA.configure(apiKey: 'adn_test_fixture');
    AppDNA.deepLinks.setDelegate(_LaterLinks(false));
    expect(await fire('shouldOpen', link), isFalse);
    AppDNA.deepLinks.setDelegate(_LaterLinks(true));
    expect(await fire('shouldOpen', link), isTrue);
  });

  test('a plain bool override still works (FutureOr keeps old hosts compiling)', () async {
    await AppDNA.configure(apiKey: 'adn_test_fixture');
    AppDNA.deepLinks.setDelegate(_SyncLinks());
    expect(await fire('shouldOpen', link), isFalse);
  });

  test('shouldShowMessage may answer later too', () async {
    await AppDNA.configure(apiKey: 'adn_test_fixture');
    AppDNA.inAppMessages.setDelegate(_LaterMessages());
    expect(await fire('shouldShowMessage', {'messageId': 'm1'}), isFalse);
  });

  test('no delegate allows', () async {
    await AppDNA.configure(apiKey: 'adn_test_fixture');
    expect(await fire('shouldOpen', link), isTrue);
  });
}
