// A mock handler is set and torn down on the one messenger.
// ignore_for_file: cascade_invocations

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// The camera plugin (`mobile_scanner`) behind its method and event
/// channels, for a widget test: no camera runs. The permission answer is set
/// by [permissionGranted]; [emit] plays a QR code the camera read.
///
/// Call [install] in the test body (it removes itself when the test ends).
class FakeScannerCamera {
  static const _method = MethodChannel(
    'dev.steenbakker.mobile_scanner/scanner/method',
  );
  static const _events = EventChannel(
    'dev.steenbakker.mobile_scanner/scanner/event',
  );
  static const _orientation = EventChannel(
    'dev.steenbakker.mobile_scanner/scanner/deviceOrientation',
  );

  /// False plays a camera the user switched off for the app (BRQ-06 A4).
  bool permissionGranted = true;

  /// How many times the camera was started.
  int starts = 0;

  MockStreamHandlerEventSink? _sink;

  /// Installs the channel handlers for the running test.
  void install() {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger
      ..setMockMethodCallHandler(_method, _onCall)
      ..setMockStreamHandler(
        _events,
        MockStreamHandler.inline(
          onListen: (arguments, events) {
            _sink = events;
          },
          onCancel: (arguments) {
            _sink = null;
          },
        ),
      )
      ..setMockStreamHandler(
        _orientation,
        MockStreamHandler.inline(onListen: (arguments, events) {}),
      );
    addTearDown(() {
      messenger
        ..setMockMethodCallHandler(_method, null)
        ..setMockStreamHandler(_events, null)
        ..setMockStreamHandler(_orientation, null);
    });
  }

  Future<Object?> _onCall(MethodCall call) async {
    switch (call.method) {
      case 'state':
        return permissionGranted ? 1 : 2;
      case 'request':
        return permissionGranted;
      case 'start':
        starts++;
        return <String, Object?>{
          'textureId': 1,
          'cameraDirection': 1,
          'currentTorchState': -1,
          'numberOfCameras': 1,
          'size': <String, Object?>{'width': 640.0, 'height': 480.0},
          'handlesCropAndRotation': true,
          'naturalDeviceOrientation': 'PORTRAIT_UP',
          'sensorOrientation': 90,
        };
      default:
        return null;
    }
  }

  /// The camera reads a QR code with [value].
  void emit(String value) {
    _sink?.success(<String, Object?>{
      'name': 'barcode',
      'data': [
        <String, Object?>{'rawValue': value, 'format': 256},
      ],
    });
  }
}
