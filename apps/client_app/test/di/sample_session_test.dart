import 'package:client_app/di/sample_session.dart';
import 'package:client_auth/client_auth.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

class _Tokens implements TokenStorage {
  String? refresh;

  @override
  Future<void> clearTokens() async => refresh = null;

  @override
  Future<bool> containsRefreshToken() async => refresh != null;

  @override
  Future<String?> getAccessToken() async => null;

  @override
  Future<String?> getRefreshToken() async => refresh;

  @override
  Future<void> saveAccessToken(String token) async {}

  @override
  Future<void> saveRefreshToken(String token) async => refresh = token;
}

class _Storage implements LocalStorage {
  final Map<String, String> values = {};

  @override
  Future<void> write({required String key, required String value}) async =>
      values[key] = value;

  @override
  Future<String?> read({required String key}) async => values[key];

  @override
  Future<void> delete({required String key}) async => values.remove(key);

  @override
  Future<void> deleteAll() async => values.clear();

  @override
  Future<bool> containsKey({required String key}) async =>
      values.containsKey(key);

  @override
  Future<Map<String, String>> readAll() async => {...values};
}

class _SampleAuth implements AuthRemoteDataSource, SampleDataSource {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _RealAuth implements AuthRemoteDataSource {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

GetIt _container(_Storage storage, _Tokens tokens, AuthRemoteDataSource auth) =>
    GetIt.asNewInstance()
      ..registerSingleton<SampleWorld>(SampleWorld())
      ..registerSingleton<LocalStorage>(storage)
      ..registerSingleton<TokenStorage>(tokens)
      ..registerSingleton<AuthRemoteDataSource>(auth);

void main() {
  late _Storage storage;
  late _Tokens tokens;

  setUp(() {
    storage = _Storage();
    tokens = _Tokens()..refresh = 'refresh';
  });

  test(
    'the person and the session both survive a restart',
    () async {
      final first = _container(storage, tokens, _SampleAuth());
      await first<SampleWorld>().restore(storage);
      first<SampleWorld>().current = SampleIdentity(
        userId: 'a',
        displayName: 'Alex',
      );

      final second = _container(storage, tokens, _SampleAuth());
      await restoreSampleSession(second);

      expect(second<SampleWorld>().current?.displayName, 'Alex');
      expect(tokens.refresh, 'refresh');
    },
  );

  test('a session without its person ends', () async {
    final container = _container(storage, tokens, _SampleAuth());

    await restoreSampleSession(container);

    expect(container<SampleWorld>().current, isNull);
    expect(tokens.refresh, isNull);
  });

  test('signing out is kept across a restart', () async {
    final first = _container(storage, tokens, _SampleAuth());
    await first<SampleWorld>().restore(storage);
    first<SampleWorld>().current = SampleIdentity(
      userId: 'a',
      displayName: 'Alex',
    );
    first<SampleWorld>().current = null;
    tokens.refresh = null;

    final second = _container(storage, tokens, _SampleAuth());
    await restoreSampleSession(second);

    expect(second<SampleWorld>().current, isNull);
  });

  test('a real sign-in data source keeps its session', () async {
    final container = _container(storage, tokens, _RealAuth());

    await restoreSampleSession(container);

    expect(tokens.refresh, 'refresh');
  });
}
