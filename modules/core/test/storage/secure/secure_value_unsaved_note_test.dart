import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/breakable_secure_storage.dart';
import '../../support/local_storage_of_device.dart';

void main() {
  /// A full device: what it holds can be read, nothing new can be saved.
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/shared_preferences'),
          (call) async => call.method.startsWith('getAll')
              ? <String, Object>{}
              : throw PlatformException(code: 'full'),
        );
  });

  test('a value that can be neither deleted nor noted is absent until the '
      'app is closed', () async {
    final device = BreakableSecureStorage({'name': 'content'})..broken = true;
    final value = SecureValue('name', device, await localStorageOfDevice());

    await expectLater(value.delete(), throwsA(isA<PlatformException>()));
    device.broken = false;

    expect(await value.read(), isNull);
    expect(await value.exists(), isFalse);
    expect(device.values, {'name': 'content'});
  });
}
