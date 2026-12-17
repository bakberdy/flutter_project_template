import 'package:client_preferences/src/features/user_preferences/data/api/settings_api.dart';
import 'package:client_preferences/src/features/user_preferences/data/datasources/settings_remote_data_source.dart';
import 'package:client_preferences/src/features/user_preferences/data/repositories/settings_repository_impl.dart';
import 'package:client_preferences/src/features/user_preferences/data/services/interface_language_sync_impl.dart';
import 'package:client_preferences/src/features/user_preferences/domain/entities/consent_kind.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../support/settings_fixtures.dart';

class _MockRemote extends Mock implements SettingsRemoteDataSource {}

UserSettingsResponse _settings({String feedMode = 'personalized'}) =>
    UserSettingsResponse.fromJson({
      'interface_language': 'system',
      'effective_language': 'ru',
      'feed_mode': feedMode,
    });

Map<String, Object?> _state({
  required bool granted,
  required String documentType,
  required String version,
}) => {
  'granted': granted,
  'documents': [
    {'document_type': documentType, 'version': version},
  ],
  'changed_at': null,
  'method': null,
  'reset_due_to_text_change': false,
};

UserConsentsResponse _consents({bool c2 = false, bool c5 = true}) =>
    UserConsentsResponse.fromJson({
      'c1': _state(
        granted: true,
        documentType: 'personal_data_consent',
        version: '1.0',
      ),
      'c2': _state(
        granted: c2,
        documentType: 'consent_c2_location',
        version: '1.0',
      ),
      'c5': _state(
        granted: c5,
        documentType: 'consent_c5_marketing',
        version: '1.2',
      ),
      'marketing_max_sends_per_7_days': 2,
      'pending_consents': <Object?>[],
    });

void main() {
  late _MockRemote remote;
  late SettingsRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(const UserSettingsUpdateRequest());
    registerFallbackValue(
      const UserConsentRequest(
        consentType: UserConsentType.c2,
        granted: true,
        method: UserConsentRequestMethod.settings,
        documents: [],
      ),
    );
  });

  setUp(() {
    remote = _MockRemote();
    repository = SettingsRepositoryImpl(remote);
    when(remote.getSettings).thenAnswer((_) async => _settings());
    when(remote.getConsents).thenAnswer((_) async => _consents());
  });

  test('load reads the feed mode, C2 and C5 and the marketing limit', () async {
    final data = (await repository.load()).toOption().toNullable();

    expect(data, settingsData);
  });

  test('the non-personalized feed reads as not personalized', () async {
    when(
      remote.getSettings,
    ).thenAnswer((_) async => _settings(feedMode: 'non_personalized'));

    final data = (await repository.load()).toOption().toNullable();

    expect(data?.feedPersonalized, isFalse);
  });

  test('setting the feed mode patches only the feed mode', () async {
    when(() => remote.updateSettings(any())).thenAnswer(
      (_) async => _settings(feedMode: 'non_personalized'),
    );

    await repository.setFeedPersonalized(personalized: false);

    final request =
        verify(() => remote.updateSettings(captureAny())).captured.single
            as UserSettingsUpdateRequest;
    expect(request.toJson(), {'feed_mode': 'non_personalized'});
  });

  test('a consent is recorded as C2 with its documents and method', () async {
    when(() => remote.recordConsent(any())).thenAnswer(
      (_) async => _consents(c2: true),
    );

    final result = await repository.recordConsent(
      kind: ConsentKind.location,
      granted: true,
      current: settingsData.location,
    );

    final request =
        verify(() => remote.recordConsent(captureAny())).captured.single
            as UserConsentRequest;
    expect(request.toJson(), {
      'consent_type': 'c2',
      'granted': true,
      'method': 'settings',
      'documents': [
        {'document_type': 'consent_c2_location', 'version': '1.0'},
      ],
    });
    expect(result.toOption().toNullable()?.granted, isTrue);
  });

  test('a failing read is a failure', () async {
    when(remote.getConsents).thenThrow(StateError('bad'));

    expect((await repository.load()).isLeft(), isTrue);
  });

  group('InterfaceLanguageSyncImpl', () {
    for (final (code, expected) in [
      ('ru', 'ru'),
      ('kk', 'kk'),
      ('en', 'en'),
      (null, 'system'),
    ]) {
      test('$code is sent as $expected', () async {
        when(() => remote.updateSettings(any())).thenAnswer(
          (_) async => _settings(),
        );

        final result = await InterfaceLanguageSyncImpl(remote).push(code);

        expect(result.isRight(), isTrue);

        final request =
            verify(() => remote.updateSettings(captureAny())).captured.single
                as UserSettingsUpdateRequest;
        expect(request.toJson(), {'interface_language': expected});
      });
    }

    test('a server that cannot be reached is a failure', () async {
      when(() => remote.updateSettings(any())).thenThrow(Exception('offline'));

      final result = await InterfaceLanguageSyncImpl(remote).push('ru');

      expect(result.isLeft(), isTrue);
    });
  });
}
