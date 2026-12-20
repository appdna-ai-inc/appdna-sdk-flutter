import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:appdna_sdk/appdna_sdk.dart';

/// The two restore calls on `AppDNA.billing`.
///
///  - `restorePurchases()` keeps its `Future<List<Entitlement>>` type. The bridges now answer every
///    current entitlement plus a row for each product native restored that `getEntitlements()` does not
///    hold, so under a purchase controller it is no longer `[]` (Android: `RestorePurchasesBridgeTest`,
///    which carries the red control for that defect). This pins the facade's parsing of that answer.
///  - `restorePurchaseProductIds()` is new: the restored product ids, as native returns them, over its own
///    channel method.
///
/// NEGATIVE CONTROL: point `restorePurchaseProductIds()` at the `restorePurchases` channel method and the
/// second group's first test fails on `called`. The red control for the `[]` defect itself is in the
/// Kotlin bridge test, where the defect lived.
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

  void failWith(String errorType) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall call) async {
      called.add(call.method);
      throw PlatformException(
          code: 'RESTORE_ERROR',
          message: 'No billing provider configured',
          details: {'errorType': errorType});
    });
  }

  final restoreError = isA<PlatformException>()
      .having((e) => e.code, 'code', 'RESTORE_ERROR')
      .having((e) => (e.details as Map)['errorType'], 'errorType', 'providerNotAvailable');

  group('restorePurchases() -> List<Entitlement>', () {
    test('parses the entitlement rows the bridge answers, including a controller-restored product', () async {
      nativeAnswer = <Object?>[
        // A product the store holds: its real fields.
        {
          'productId': 'premium_annual',
          'store': 'google_play',
          'status': 'active',
          'expiresAt': '2027-12-20T00:00:00Z',
          'isTrial': true,
          'offerType': 'free_trial',
        },
        // A product only the purchase controller restored: the row the bridge builds for it.
        {
          'productId': 'premium_monthly',
          'store': 'google_play',
          'status': 'active',
          'expiresAt': null,
          'isTrial': false,
          'offerType': null,
        },
      ];
      final restored = await AppDNA.billing.restorePurchases();
      expect(called, ['restorePurchases']);
      expect(restored.map((e) => e.productId), ['premium_annual', 'premium_monthly']);
      expect(restored.first.expiresAt, '2027-12-20T00:00:00Z');
      expect(restored.first.isTrial, isTrue);
      expect(restored.first.offerType, 'free_trial');
      expect(restored.last.status, 'active');
      expect(restored.last.expiresAt, isNull);
      expect(restored.last.isTrial, isFalse);
    });

    test('nothing restored and nothing held is an empty list', () async {
      nativeAnswer = <Object?>[];
      expect(await AppDNA.billing.restorePurchases(), isEmpty);
    });

    test('a failed restore throws the native RESTORE_ERROR', () async {
      failWith('providerNotAvailable');
      await expectLater(AppDNA.billing.restorePurchases(), throwsA(restoreError));
    });
  });

  group('restorePurchaseProductIds() -> List<String>', () {
    test('returns the product ids native restored, over its own channel method', () async {
      nativeAnswer = <Object?>['premium_monthly', 'premium_annual'];
      final restored = await AppDNA.billing.restorePurchaseProductIds();
      expect(called, ['restorePurchaseProductIds']);
      expect(restored, ['premium_monthly', 'premium_annual']);
    });

    test('nothing restored is an empty list', () async {
      nativeAnswer = <Object?>[];
      expect(await AppDNA.billing.restorePurchaseProductIds(), isEmpty);
    });

    test('a failed restore throws the native RESTORE_ERROR', () async {
      failWith('providerNotAvailable');
      await expectLater(AppDNA.billing.restorePurchaseProductIds(), throwsA(restoreError));
      expect(called, ['restorePurchaseProductIds']);
    });
  });
}
