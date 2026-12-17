import 'package:client_profile/src/common/domain/own_profile_changes.dart';
import 'package:client_profile/src/features/profile_editor/domain/entities/editable_profile.dart';
import 'package:client_profile/src/features/profile_editor/domain/failures/display_name_failure.dart';
import 'package:client_profile/src/features/profile_editor/domain/repositories/profile_editor_repository.dart';
import 'package:client_profile/src/features/profile_editor/domain/usecases/load_profile_editor_use_case.dart';
import 'package:client_profile/src/features/profile_editor/domain/usecases/save_profile_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../support/profile_editor_fixtures.dart';

class _MockRepo extends Mock implements ProfileEditorRepository {}

class _MockCatalogs extends Mock implements CatalogRepository {}

class _MockAnalyticsProvider extends Mock implements AnalyticsProvider {}

void main() {
  late _MockRepo repo;
  late _MockAnalyticsProvider analytics;

  setUpAll(() {
    registerFallbackValue(savedProfile);
    registerFallbackValue(const AnalyticsEvent(name: 'fallback'));
  });

  setUp(() {
    repo = _MockRepo();
    analytics = _MockAnalyticsProvider();
    when(() => analytics.track(any())).thenAnswer((_) async {});
    Analytics.initialize([analytics]);
  });

  tearDown(() => Analytics.initialize([]));

  group('LoadProfileEditorUseCase', () {
    late _MockCatalogs catalogs;
    late LoadProfileEditorUseCase useCase;

    setUp(() {
      catalogs = _MockCatalogs();
      useCase = LoadProfileEditorUseCase(repo, catalogs);
      when(() => repo.load())
          .thenAnswer((_) async => const Right(savedProfile));
      when(
        () => catalogs.cities(languageCode: any(named: 'languageCode')),
      ).thenAnswer((_) async => const Right([almaty, astana]));
      when(
        () => catalogs.categories(languageCode: any(named: 'languageCode')),
      ).thenAnswer((_) async => const Right([hiking, board]));
    });

    test('loads the profile and the catalogs, categories in order', () async {
      final data = (await useCase('kk')).toOption().toNullable();

      expect(data?.profile, savedProfile);
      expect(data?.cities, [almaty, astana]);
      expect(data?.categories, [board, hiking]);
      verify(() => catalogs.cities(languageCode: 'kk')).called(1);
    });

    test('any failing part is a tracked failure', () async {
      when(() => repo.load()).thenAnswer(
        (_) async => const Left(NoConnectionFailure(source: 't')),
      );

      final result = await useCase('en');

      expect(result.isLeft(), isTrue);
      verify(() => analytics.track(any())).called(1);
    });

    test('an empty city catalog cannot be edited', () async {
      when(
        () => catalogs.cities(languageCode: any(named: 'languageCode')),
      ).thenAnswer((_) async => const Right([]));

      final failure = (await useCase('en')).swap().toOption().toNullable();

      expect(failure, isA<InvalidResponseFailure>());
    });
  });

  group('SaveProfileUseCase', () {
    late OwnProfileChanges changes;
    late SaveProfileUseCase useCase;
    late int notified;

    setUp(() {
      changes = OwnProfileChanges();
      notified = 0;
      changes.stream.listen((_) => notified++);
      useCase = SaveProfileUseCase(repo, changes);
      when(() => repo.save(any())).thenAnswer(
        (invocation) async =>
            Right(invocation.positionalArguments.first as EditableProfile),
      );
    });

    test('a name under 2 characters sends nothing', () async {
      final result = await useCase(savedProfile.copyWith(displayName: ' A '));

      expect(
        result.swap().toOption().toNullable(),
        isA<DisplayNameTooShortFailure>(),
      );
      verifyNever(() => repo.save(any()));
      expect(notified, 0);
    });

    test('a name over 40 characters sends nothing', () async {
      final result = await useCase(
        savedProfile.copyWith(displayName: 'a' * 41),
      );

      expect(
        result.swap().toOption().toNullable(),
        isA<DisplayNameTooLongFailure>(),
      );
      verifyNever(() => repo.save(any()));
    });

    test('the length counts characters, not UTF-16 units', () async {
      // 40 emoji are 80 UTF-16 units but 40 characters.
      final result = await useCase(
        savedProfile.copyWith(displayName: '😀' * 40),
      );

      expect(result.isRight(), isTrue);
    });

    test('a saved profile is returned and tells the own profile', () async {
      final edited = savedProfile.copyWith(languages: ['ru', 'kk']);

      final result = await useCase(edited);

      expect(result.toOption().toNullable(), edited);
      expect(notified, 1);
    });

    test('a failed save is tracked once and tells nothing', () async {
      when(() => repo.save(any())).thenAnswer(
        (_) async => const Left(DisplayNameNotAllowedFailure(source: 't')),
      );

      final result = await useCase(savedProfile);

      expect(result.isLeft(), isTrue);
      expect(notified, 0);
      verify(() => analytics.track(any())).called(1);
    });
  });
}
