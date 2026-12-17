// A mock handler is set and torn down on the one messenger.
// ignore_for_file: cascade_invocations

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// The settings plugin (`app_settings`) behind its method channel: counts how
/// often the system settings were opened.
class FakeAppSettings {
  static const _method = MethodChannel('com.spencerccf.app_settings/methods');

  int opened = 0;

  void install() {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(_method, (call) async {
      if (call.method == 'openSettings') opened++;
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(_method, null));
  }
}
