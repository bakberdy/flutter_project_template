import 'dart:convert';

import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';
import 'package:shared/src/features/current_user/data/datasources/user_local_data_source.dart';

void main() {
  late _MockSecureStorage storage;
  late _MockLocalStorage notes;
  late Set<Object?> noted;
  late UserLocalDataSourceImpl source;

  setUp(() {
    storage = _MockSecureStorage();
    notes = _MockLocalStorage();
    noted = {};
    when(() => notes.containsKey(key: any(named: 'key')))
        .thenAnswer((call) async => noted.contains(call.namedArguments[#key]));
    when(
      () => notes.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenAnswer((call) async => noted.add(call.namedArguments[#key]));
    source = UserLocalDataSourceImpl(storage, notes);
    when(
      () => storage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenAnswer((_) async {});
    when(() => storage.delete(key: any(named: 'key'))).thenAnswer((_) async {});
  });

  test('writes the user as JSON and reads it back', () async {
    String? saved;
    when(
      () => storage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenAnswer((invocation) async {
      saved = invocation.namedArguments[#value] as String;
    });
    await source.write(_account);
    when(() => storage.read(key: UserLocalDataSourceImpl.key))
        .thenAnswer((_) async => saved);

    expect(await source.read(), _account);
    expect(jsonDecode(saved ?? ''), isA<Map<String, dynamic>>());
  });

  test('nothing saved reads as null', () async {
    when(() => storage.read(key: UserLocalDataSourceImpl.key))
        .thenAnswer((_) async => null);

    expect(await source.read(), isNull);
  });

  test('an unreadable value reads as null and is removed', () async {
    when(() => storage.read(key: UserLocalDataSourceImpl.key))
        .thenAnswer((_) async => 'not json');

    expect(await source.read(), isNull);
    verify(() => storage.delete(key: UserLocalDataSourceImpl.key)).called(1);
  });

  test('a user the device refuses to delete reads as null', () async {
    when(() => storage.read(key: UserLocalDataSourceImpl.key))
        .thenAnswer((_) async => jsonEncode(_account.toJson()));
    when(() => storage.delete(key: UserLocalDataSourceImpl.key))
        .thenThrow(PlatformException(code: 'storage'));
    expect(await source.read(), _account);

    await expectLater(source.delete(), throwsA(isA<PlatformException>()));

    expect(await source.read(), isNull);
  });
}

final _account = AccountModel(
  id: 'user-1',
  status: UserStatus.active,
  isVerified: true,
  createdAt: DateTime.utc(2026),
  displayName: 'Aida',
);

class _MockSecureStorage extends Mock implements SecureStorage {}

class _MockLocalStorage extends Mock implements LocalStorage {}
