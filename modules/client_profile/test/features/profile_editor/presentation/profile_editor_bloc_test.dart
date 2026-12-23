import 'dart:async';

import 'package:client_profile/src/features/profile_editor/domain/entities/editable_profile.dart';
import 'package:client_profile/src/features/profile_editor/domain/failures/display_name_failure.dart';
import 'package:client_profile/src/features/profile_editor/domain/usecases/load_profile_editor_use_case.dart';
import 'package:client_profile/src/features/profile_editor/domain/usecases/save_profile_use_case.dart';
import 'package:client_profile/src/features/profile_editor/domain/usecases/update_profile_draft_use_case.dart';
import 'package:client_profile/src/features/profile_editor/presentation/blocs/profile_editor/profile_editor_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/profile_editor_fixtures.dart';

class _MockLoad extends Mock implements LoadProfileEditorUseCase {}

class _MockSave extends Mock implements SaveProfileUseCase {}

void main() {
  late _MockLoad load;
  late _MockSave save;
  late ProfileEditorBloc bloc;

  setUpAll(() {
    registerFallbackValue(savedProfile);
    registerFallbackValue(const NoParams());
  });

  setUp(() {
    load = _MockLoad();
    save = _MockSave();
    when(() => load(any())).thenAnswer((_) async => const Right(savedProfile));
    bloc = ProfileEditorBloc(
      load,
      save,
      const UpdateProfileDraftUseCase(),
    );
  });

  tearDown(() => bloc.close());

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  Future<void> opened() async {
    bloc.add(const ProfileEditorEvent.started());
    await settle();
  }

  Future<void> closed() async {
    bloc.add(const ProfileEditorEvent.closed());
    await settle();
  }

  test('started loads the profile into the draft, not dirty', () async {
    await opened();

    expect(bloc.state.status, isA<SuccessStateStatus>());
    expect(bloc.state.draft, savedProfile);
    expect(bloc.state.leaveFreely, isTrue);
    expect(bloc.state.saveButton, ButtonStatus.disabled);
    verify(() => load(any())).called(1);
  });

  test('a failed load shows the error and Retry loads again', () async {
    when(() => load(any())).thenAnswer(
      (_) async => const Left(NoConnectionFailure(source: 't')),
    );
    await opened();
    expect(bloc.state.status, isA<ErrorStateStatus>());
    expect(bloc.state.draft, isNull);

    when(() => load(any())).thenAnswer((_) async => const Right(savedProfile));
    bloc.add(const ProfileEditorEvent.retried());
    await settle();
    expect(bloc.state.draft, savedProfile);
  });

  test('Retry loads with the failure on screen', () async {
    when(() => load(any())).thenAnswer(
      (_) async => const Left(NoConnectionFailure(source: 't')),
    );
    await opened();

    final pending = Completer<Either<Failure, EditableProfile>>();
    when(() => load(any())).thenAnswer((_) => pending.future);
    bloc.add(const ProfileEditorEvent.retried());
    await settle();
    expect(bloc.state.retryButton, ButtonStatus.loading);
    expect(bloc.state.status, isA<ErrorStateStatus>());

    pending.complete(const Right(savedProfile));
    await settle();
    expect(bloc.state.retryButton, ButtonStatus.enabled);
    expect(bloc.state.status, isA<SuccessStateStatus>());
  });

  test('a second tap on Retry while it runs is dropped', () async {
    when(() => load(any())).thenAnswer(
      (_) async => const Left(NoConnectionFailure(source: 't')),
    );
    await opened();
    clearInteractions(load);
    final answer = Completer<Either<Failure, EditableProfile>>();
    when(() => load(any())).thenAnswer((_) => answer.future);

    bloc
      ..add(const ProfileEditorEvent.retried())
      ..add(const ProfileEditorEvent.retried());
    await settle();
    answer.complete(const Right(savedProfile));
    await settle();

    verify(() => load(any())).called(1);
    expect(bloc.state.draft, savedProfile);
  });

  test('an edit makes the draft dirty; undoing it makes it clean', () async {
    await opened();

    bloc.add(const ProfileEditorEvent.nameChanged('Aida'));
    await settle();

    expect(bloc.state.leaveFreely, isFalse);
    expect(bloc.state.saveButton, ButtonStatus.enabled);

    bloc.add(const ProfileEditorEvent.nameChanged('Aida Nur'));
    await settle();

    expect(bloc.state.leaveFreely, isTrue);
    expect(bloc.state.saveButton, ButtonStatus.disabled);
  });

  test('save stores the result and the draft is clean again', () async {
    await opened();
    bloc.add(const ProfileEditorEvent.nameChanged('Aida'));
    await settle();
    final edited = bloc.state.draft ?? savedProfile;
    when(() => save(any())).thenAnswer((_) async => Right(edited));

    bloc.add(const ProfileEditorEvent.saved());
    await settle();

    expect(bloc.state.status, isA<SuccessStateStatus>());
    expect(bloc.state.leaveFreely, isTrue);
    expect(bloc.state.saveButton, ButtonStatus.disabled);
    expect(bloc.state.saves, 1);
    verify(() => save(edited)).called(1);
  });

  group('opened again', () {
    test(
      'starts from the saved profile and keeps the count of saves',
      () async {
        await opened();
        bloc.add(const ProfileEditorEvent.nameChanged('Aida'));
        await settle();
        when(() => save(any()))
            .thenAnswer((_) async => const Right(savedProfile));
        bloc.add(const ProfileEditorEvent.saved());
        await settle();
        bloc.add(const ProfileEditorEvent.nameChanged('Dana'));
        await settle();

        await opened();

        expect(bloc.state.draft, savedProfile);
        expect(bloc.state.leaveFreely, isTrue);
        expect(bloc.state.saveButton, ButtonStatus.disabled);
        expect(bloc.state.saves, 1);
      },
    );

    test('a load of the earlier opening does not fill the new one', () async {
      final first = Completer<Either<Failure, EditableProfile>>();
      when(() => load(any())).thenAnswer((_) => first.future);
      await opened();
      when(() => load(any()))
          .thenAnswer((_) async => const Right(savedProfile));
      await opened();
      expect(bloc.state.draft, savedProfile);

      first.complete(Right(savedProfile.copyWith(displayName: 'Old')));
      await settle();

      expect(bloc.state.draft, savedProfile);
    });

    test('Retry loads while the Retry of the earlier opening hangs', () async {
      const failed = Left<Failure, EditableProfile>(
        NoConnectionFailure(source: 't'),
      );
      when(() => load(any())).thenAnswer((_) async => failed);
      await opened();
      final hanging = Completer<Either<Failure, EditableProfile>>();
      when(() => load(any())).thenAnswer((_) => hanging.future);
      bloc.add(const ProfileEditorEvent.retried());
      await settle();
      when(() => load(any())).thenAnswer((_) async => failed);
      await opened();
      expect(bloc.state.status, isA<ErrorStateStatus>());

      when(() => load(any()))
          .thenAnswer((_) async => const Right(savedProfile));
      bloc.add(const ProfileEditorEvent.retried());
      await settle();
      expect(bloc.state.draft, savedProfile);

      hanging.complete(Right(savedProfile.copyWith(displayName: 'Old')));
      await settle();
      expect(bloc.state.draft, savedProfile);
    });

    test('a save of the earlier opening is counted and leaves the fields '
        'alone', () async {
      await opened();
      bloc.add(const ProfileEditorEvent.nameChanged('Aida'));
      await settle();
      final first = Completer<Either<Failure, EditableProfile>>();
      when(() => save(any())).thenAnswer((_) => first.future);
      bloc.add(const ProfileEditorEvent.saved());
      await settle();

      await opened();
      bloc.add(const ProfileEditorEvent.nameChanged('Dana'));
      await settle();
      first.complete(Right(savedProfile.copyWith(displayName: 'Aida')));
      await settle();

      expect(bloc.state.saves, 1);
      expect(bloc.state.draft?.displayName, 'Dana');
      expect(bloc.state.saveButton, ButtonStatus.enabled);
    });

    test('a failed save of the earlier opening changes nothing', () async {
      await opened();
      bloc.add(const ProfileEditorEvent.nameChanged('Aida'));
      await settle();
      final first = Completer<Either<Failure, EditableProfile>>();
      when(() => save(any())).thenAnswer((_) => first.future);
      bloc.add(const ProfileEditorEvent.saved());
      await settle();
      await opened();
      final before = bloc.state;

      first.complete(const Left(NoConnectionFailure(source: 't')));
      await settle();

      expect(bloc.state, before);
    });
  });

  group('closed', () {
    test('empties the fields and keeps the count of saves', () async {
      await opened();
      bloc.add(const ProfileEditorEvent.nameChanged('Aida'));
      await settle();
      when(() => save(any()))
          .thenAnswer((_) async => const Right(savedProfile));
      bloc.add(const ProfileEditorEvent.saved());
      await settle();
      bloc.add(const ProfileEditorEvent.nameChanged('Dana'));
      await settle();

      await closed();

      expect(
        bloc.state,
        ProfileEditorState(opening: bloc.state.opening, saves: 1),
      );
    });

    test('a load that still runs fills nothing', () async {
      final answer = Completer<Either<Failure, EditableProfile>>();
      when(() => load(any())).thenAnswer((_) => answer.future);
      await opened();

      await closed();
      answer.complete(const Right(savedProfile));
      await settle();

      expect(bloc.state.draft, isNull);
    });

    test('a save that still runs is counted and fills nothing', () async {
      await opened();
      bloc.add(const ProfileEditorEvent.nameChanged('Aida'));
      await settle();
      final answer = Completer<Either<Failure, EditableProfile>>();
      when(() => save(any())).thenAnswer((_) => answer.future);
      bloc.add(const ProfileEditorEvent.saved());
      await settle();

      await closed();
      answer.complete(Right(savedProfile.copyWith(displayName: 'Aida')));
      await settle();

      expect(bloc.state.saves, 1);
      expect(bloc.state.draft, isNull);
    });

    test('an earlier page gone last leaves the fields of the next', () async {
      await opened();
      await opened();
      bloc.add(const ProfileEditorEvent.nameChanged('Dana'));
      await settle();

      await closed();
      expect(bloc.state.draft?.displayName, 'Dana');

      await closed();
      expect(bloc.state.draft, isNull);
    });
  });

  test(
    'Save loads while it runs and is enabled again after a failure',
    () async {
      await opened();
      bloc.add(const ProfileEditorEvent.nameChanged('Aida'));
      await settle();
      final pending = Completer<Either<Failure, EditableProfile>>();
      when(() => save(any())).thenAnswer((_) => pending.future);

      bloc.add(const ProfileEditorEvent.saved());
      await settle();
      expect(bloc.state.saveButton, ButtonStatus.loading);

      pending.complete(const Left(NoConnectionFailure(source: 't')));
      await settle();
      expect(bloc.state.saveButton, ButtonStatus.enabled);
      expect(bloc.state.status, isA<ErrorStateStatus>());
    },
  );

  test('an invalid name fails the save and keeps the draft', () async {
    await opened();
    bloc.add(const ProfileEditorEvent.nameChanged('A'));
    await settle();
    when(() => save(any())).thenAnswer(
      (_) async => const Left(
        DisplayNameTooShortFailure(minLength: 2, source: 't'),
      ),
    );

    bloc.add(const ProfileEditorEvent.saved());
    await settle();

    expect(
      bloc.state.status,
      isA<ErrorStateStatus>().having(
        (s) => s.failure,
        'failure',
        isA<DisplayNameTooShortFailure>(),
      ),
    );
    expect(bloc.state.draft?.displayName, 'A');
    expect(bloc.state.name.isInvalid, isTrue);
    expect(bloc.state.name.failure, isA<DisplayNameTooShortFailure>());
    expect(bloc.state.leaveFreely, isFalse);
    expect(bloc.state.saveButton, ButtonStatus.enabled);

    // The next edit clears the error.
    bloc.add(const ProfileEditorEvent.nameChanged('Ai'));
    await settle();
    expect(bloc.state.status, isA<SuccessStateStatus>());
    expect(bloc.state.name.isInvalid, isFalse);
  });

  test('a second tap on Save while it runs is dropped', () async {
    await opened();
    bloc.add(const ProfileEditorEvent.nameChanged('Aida'));
    await settle();
    when(() => save(any())).thenAnswer((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 20));
      return Right(bloc.state.draft ?? savedProfile);
    });

    bloc
      ..add(const ProfileEditorEvent.saved())
      ..add(const ProfileEditorEvent.saved());
    await Future<void>.delayed(const Duration(milliseconds: 60));

    verify(() => save(any())).called(1);
  });
}
