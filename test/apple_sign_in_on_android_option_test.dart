// apple_sign_in_on_android_option_test.dart
//
// #3137 — `appleSignInOnAndroid` crosses the channel only when the host set it. The native half
// (the plugin's `parseOptions` turning it into `AppDNAOptions.appleSignInOnAndroid`, unset = off) is
// pinned by `AppdnaParseOptionsTest` (Android).

import 'package:flutter_test/flutter_test.dart';
import 'package:appdna_sdk/appdna_sdk.dart';

void main() {
  test('appleSignInOnAndroid is sent when set and absent when not', () {
    expect(const AppDNAOptions(appleSignInOnAndroid: true).toMap()['appleSignInOnAndroid'], true);
    expect(const AppDNAOptions(appleSignInOnAndroid: false).toMap()['appleSignInOnAndroid'], false);
    expect(const AppDNAOptions().toMap().containsKey('appleSignInOnAndroid'), false);
  });
}
