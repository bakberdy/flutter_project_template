import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/breakable_secure_storage.dart';
import '../../support/local_storage_of_device.dart';

final _refused = throwsA(isA<PlatformException>());

void main() {
  late BreakableSecureStorage device;
  late TokenStorage tokens;

  /// The app starts on the same device.
  Future<void> start() async => tokens = await TokenStorageImpl.create(
    device,
    await localStorageOfDevice(),
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    device = BreakableSecureStorage({});
    await start();
    await tokens.saveRefreshToken('old refresh');
    await tokens.saveAccessToken('old access');
  });

  Future<void> expectNoTokens() async {
    expect(await tokens.getAccessToken(), isNull);
    expect(await tokens.getRefreshToken(), isNull);
    expect(await tokens.containsRefreshToken(), isFalse);
  }

  test('a start keeps the tokens of a session', () async {
    await start();

    expect(await tokens.getAccessToken(), 'old access');
    expect(await tokens.getRefreshToken(), 'old refresh');
    expect(await tokens.containsRefreshToken(), isTrue);
  });

  test('clearing deletes every token', () async {
    await tokens.clearTokens();

    await expectNoTokens();
    expect(device.values, isEmpty);
  });

  group('tokens the device refuses to delete', () {
    setUp(() async {
      device.broken = true;
      await expectLater(tokens.clearTokens(), _refused);
    });

    test('are absent at once and at every start', () async {
      await expectNoTokens();

      await start();
      await expectNoTokens();
      expect(device.values, hasLength(2), reason: 'refused again');
    });

    test('are deleted by the first start that can', () async {
      device.broken = false;
      await start();

      expect(device.values, isEmpty);
      await expectNoTokens();
    });

    test('do not come back with the tokens of a new sign-in', () async {
      device.broken = false;
      await tokens.saveRefreshToken('new refresh');
      expect(await tokens.getRefreshToken(), 'new refresh');
      expect(await tokens.getAccessToken(), isNull, reason: 'the old one');

      await tokens.saveAccessToken('new access');
      await start();
      expect(await tokens.getRefreshToken(), 'new refresh');
      expect(await tokens.getAccessToken(), 'new access');
    });
  });

  for (final key in ['auth_token', 'refresh_token']) {
    test('$key alone refused: the other one is deleted', () async {
      device.undeletable.add(key);

      await expectLater(tokens.clearTokens(), _refused);

      expect(device.values.keys, [key]);
      await expectNoTokens();
    });
  }
}
