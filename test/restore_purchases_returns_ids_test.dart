import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:appdna_sdk/appdna_sdk.dart';

/// `AppDNA.billing.restorePurchases()` returns the restored PRODUCT IDS.
///
/// Both natives return `[String]` / `List<String>`, React Native resolves `string[]`, and the method IR
/// (`src/lib/sdk-delegates/sdk-methods.ts`) declares `stringArray`. Flutter typed it
/// `Future<List<Entitlement>>`, so both bridges threw the ids away and answered the store's entitlements,
/// which are empty when RevenueCat or Adapty made the purchase. The bridges now pass the ids through
/// (Android: `RestoreReturnsProductIdsBridgeTest`); this pins the facade.
///
/// NEGATIVE CONTROL: with the old facade (`Entitlement.fromMap` over each element) the first test throws
/// a `TypeError`, because a product id is a `String`, not a map.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('com.appdna.sdk/billing');
  late List<String> called;
  Object? nativeAnswer;

  setUp(() {
    called = <String>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall call) async {
      called.add(call.method);
      return nativeAnswer;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('returns the product ids native restored', () async {
    nativeAnswer = <Object?>['premium_monthly', 'premium_annual'];
    final restored = await AppDNA.billing.restorePurchases();
    expect(restored, ['premium_monthly', 'premium_annual']);
    expect(called, ['restorePurchases']);
  });

  test('nothing restored is an empty list', () async {
    nativeAnswer = <Object?>[];
    expect(await AppDNA.billing.restorePurchases(), isEmpty);
  });

  test('a failed restore still throws the native RESTORE_ERROR', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall call) async {
      throw PlatformException(
          code: 'RESTORE_ERROR',
          message: 'No billing provider configured',
          details: {'errorType': 'providerNotAvailable'});
    });
    await expectLater(
      AppDNA.billing.restorePurchases(),
      throwsA(isA<PlatformException>()
          .having((e) => e.code, 'code', 'RESTORE_ERROR')
          .having((e) => (e.details as Map)['errorType'], 'errorType', 'providerNotAvailable')),
    );
  });
}
