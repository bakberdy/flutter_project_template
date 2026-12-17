// A mock handler is set and torn down on the one messenger.
// ignore_for_file: cascade_invocations

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// The brightness plugin (`screen_brightness`) behind its method channel:
/// remembers what the screen asked for. [refuse] plays a platform that
/// rejects the change.
class FakeScreenBrightness {
  static const _method = MethodChannel(
    'github.com/aaassseee/screen_brightness',
  );

  /// The application brightness set, oldest first.
  final List<double> set = [];

  /// How many times the brightness was given back.
  int resets = 0;

  bool refuse = false;

  void install() {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(_method, (call) async {
      if (refuse) throw PlatformException(code: '-10');
      switch (call.method) {
        case 'setApplicationScreenBrightness':
          final args = call.arguments as Map;
          set.add((args['brightness'] as num? ?? 0).toDouble());
        case 'resetApplicationScreenBrightness':
          resets++;
      }
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(_method, null));
  }
}
