import 'package:client_notifications/src/common/config/di/client_notifications_di.module.dart';
import 'package:client_notifications/src/common/data/datasources/firebase_push_setup_data_source.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';

class _MockFirebaseApp extends Mock implements FirebaseApp {}

const _project = FirebaseOptions(
  apiKey: 'key',
  appId: 'app',
  messagingSenderId: 'sender',
  projectId: 'project',
);

void main() {
  test('without the Firebase defines there is no project', () {
    // Tests run without FIREBASE_*, as a build whose project is not set up.
    expect(FirebasePushSetupDataSourceImpl.optionsFromEnv(), isNull);
  });

  test('without a project Firebase does not start', () async {
    var asked = false;
    final setup = FirebasePushSetupDataSourceImpl(
      options: null,
      firebaseApp: () async {
        asked = true;
        return _MockFirebaseApp();
      },
    );

    expect(await setup.start(), isFalse);
    expect(asked, isFalse);
  });

  test('with a project Firebase starts', () async {
    final setup = FirebasePushSetupDataSourceImpl(
      options: _project,
      firebaseApp: () async => _MockFirebaseApp(),
    );

    expect(await setup.start(), isTrue);
  });

  test('a Firebase that cannot start is no error', () async {
    final setup = FirebasePushSetupDataSourceImpl(
      options: _project,
      firebaseApp: () => Future.error(Exception('no Google services')),
    );

    expect(await setup.start(), isFalse);
  });

  test('Firebase starts once, whoever asks for it', () async {
    final sl = GetIt.asNewInstance();
    await ClientNotificationsPackageModule().init(
      SelectiveGetItHelper(sl, MobileServices.gms.name, {FirebaseApp}),
    );
    Future<Object?> start() => sl.getAsync<FirebaseApp>().then<Object?>(
      (_) => null,
      onError: (Object error) => error,
    );

    // A test has no Firebase, so the start fails. A second start would fail
    // with an error of its own.
    final first = await start();

    expect(first, isNotNull);
    expect(await start(), same(first));
  });
}
