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
    verify(() => save(edited)).called(1);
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
