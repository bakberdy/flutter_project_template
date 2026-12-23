import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/breakable_secure_storage.dart';
import '../../support/local_storage_of_device.dart';

final _refused = throwsA(isA<PlatformException>());

void main() {
  late BreakableSecureStorage device;
  late LocalStorage notes;
  late SecureValue value;

  Future<void> restart() async {
    notes = await localStorageOfDevice();
    value = SecureValue('name', device, notes);
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    device = BreakableSecureStorage({'name': 'old content'});
    await restart();
  });

  Future<void> expectAbsent() async {
    expect(await value.read(), isNull);
    expect(await value.exists(), isFalse);
  }

  test('is read, replaced and deleted', () async {
    expect(await value.read(), 'old content');
    expect(await value.exists(), isTrue);

    await value.write('new content');
    expect(await value.read(), 'new content');

    await value.delete();
    await expectAbsent();
    expect(device.values, isEmpty);
    expect(await notes.readAll(), isEmpty);
  });

  test('deleting nothing noted leaves the value alone', () async {
    await value.deleteNoted();

    expect(await value.read(), 'old content');
  });

  group('one the device refuses to delete', () {
    setUp(() async {
      device.broken = true;
      await expectLater(value.delete(), _refused);
    });

    test('is absent at once, also while the device still refuses', () async {
      await expectAbsent();

      device.broken = false;
      await expectAbsent();
      expect(device.values, {'name': 'old content'});
    });

    test('stays absent after a restart', () async {
      device.broken = false;
      await restart();

      await expectAbsent();
    });

    test('is noted without its content', () async {
      final noted = await notes.readAll();

      expect(noted, hasLength(1));
      expect('$noted', isNot(contains('content')));
    });

    test('is deleted on the next try, and the note with it', () async {
      await value.deleteNoted();
      expect(device.values, isNotEmpty, reason: 'refused again');
      await expectAbsent();

      device.broken = false;
      await value.deleteNoted();
      expect(device.values, isEmpty);
      expect(await notes.readAll(), isEmpty);
    });

    test('is there again once it is replaced', () async {
      device.broken = false;
      await value.write('new content');
      await restart();

      expect(await value.read(), 'new content');
      expect(await value.exists(), isTrue);
      expect(await notes.readAll(), isEmpty);
    });

    test('stays absent when it cannot be replaced', () async {
      await expectLater(value.write('new content'), _refused);

      device.broken = false;
      await expectAbsent();
    });
  });

  test('a refused deletion throws, also when it cannot be noted', () async {
    final full = _MockLocalStorage();
    when(
      () => full.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenThrow(PlatformException(code: 'full'));
    device.broken = true;

    await expectLater(SecureValue('name', device, full).delete(), _refused);
  });
}

class _MockLocalStorage extends Mock implements LocalStorage {}
