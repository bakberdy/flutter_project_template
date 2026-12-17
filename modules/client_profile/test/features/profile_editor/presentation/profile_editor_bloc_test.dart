import 'dart:async';

import 'package:client_profile/src/features/profile_editor/domain/entities/profile_editor_data.dart';
import 'package:client_profile/src/features/profile_editor/domain/failures/display_name_failure.dart';
import 'package:client_profile/src/features/profile_editor/domain/usecases/load_profile_editor_use_case.dart';
import 'package:client_profile/src/features/profile_editor/domain/usecases/save_profile_use_case.dart';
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

  setUpAll(() => registerFallbackValue(savedProfile));

  setUp(() {
    load = _MockLoad();
    save = _MockSave();
    when(() => load(any())).thenAnswer((_) async => const Right(editorData));
    bloc = ProfileEditorBloc(load, save);
  });

  tearDown(() => bloc.close());

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  Future<void> opened() async {
    bloc.add(const ProfileEditorEvent.started(languageCode: 'en'));
    await settle();
  }

  test('started loads the profile into the draft, not dirty', () async {
    await opened();

    expect(bloc.state.loadStatus, isA<SuccessStateStatus>());
    expect(bloc.state.draft, savedProfile);
    expect(bloc.state.dirty, isFalse);
    verify(() => load('en')).called(1);
  });

  test('a failed load shows the error and Retry loads again', () async {
    when(() => load(any())).thenAnswer(
      (_) async => const Left(NoConnectionFailure(source: 't')),
    );
    await opened();
    expect(bloc.state.loadStatus, isA<ErrorStateStatus>());
    expect(bloc.state.draft, isNull);

    when(() => load(any())).thenAnswer((_) async => const Right(editorData));
    await opened();
    expect(bloc.state.draft, savedProfile);
  });

  test('a retry keeps the failure while it loads; success clears it', () async {
    when(() => load(any())).thenAnswer(
      (_) async => const Left(NoConnectionFailure(source: 't')),
    );
    await opened();

    final pending = Completer<Either<Failure, ProfileEditorData>>();
    when(() => load(any())).thenAnswer((_) => pending.future);
    await opened();
    expect(bloc.state.loadStatus.isLoading, isTrue);
    expect(bloc.state.loadFailure, isA<NoConnectionFailure>());

    pending.complete(const Right(editorData));
    await settle();
    expect(bloc.state.loadFailure, isNull);
  });

  test('edits make the draft dirty; undoing them makes it clean', () async {
    await opened();

    bloc
      ..add(const ProfileEditorEvent.nameChanged('Aida'))
      ..add(const ProfileEditorEvent.cityChanged('city-astana'))
      ..add(
        const ProfileEditorEvent.interestToggled(
          id: 'cat-board',
          selected: true,
        ),
      )
      ..add(
        const ProfileEditorEvent.languageToggled(code: 'kk', selected: true),
      );
    await settle();

    expect(bloc.state.dirty, isTrue);
    expect(bloc.state.draft?.interestIds, ['cat-hiking', 'cat-board']);
    expect(bloc.state.draft?.languages, ['ru', 'kk']);

    bloc
      ..add(const ProfileEditorEvent.nameChanged('Aida Nur'))
      ..add(const ProfileEditorEvent.cityChanged('city-almaty'))
      ..add(
        const ProfileEditorEvent.interestToggled(
          id: 'cat-board',
          selected: false,
        ),
      )
      ..add(
        const ProfileEditorEvent.languageToggled(code: 'kk', selected: false),
      );
    await settle();

    expect(bloc.state.dirty, isFalse);
  });

  test('save stores the result and the draft is clean again', () async {
    await opened();
    bloc.add(const ProfileEditorEvent.nameChanged('Aida'));
    await settle();
    final edited = bloc.state.draft ?? savedProfile;
    when(() => save(any())).thenAnswer((_) async => Right(edited));

    bloc.add(const ProfileEditorEvent.saved());
    await settle();

    expect(bloc.state.saveStatus, isA<SuccessStateStatus>());
    expect(bloc.state.dirty, isFalse);
    verify(() => save(edited)).called(1);
  });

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

    expect(bloc.state.saveFailure, isA<DisplayNameTooShortFailure>());
    expect(bloc.state.draft?.displayName, 'A');
    expect(bloc.state.dirty, isTrue);

    // The next edit clears the error.
    bloc.add(const ProfileEditorEvent.nameChanged('Ai'));
    await settle();
    expect(bloc.state.saveFailure, isNull);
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
