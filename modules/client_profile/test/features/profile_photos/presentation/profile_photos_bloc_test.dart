import 'package:client_profile/src/features/profile_photos/domain/entities/photo_outcome.dart';
import 'package:client_profile/src/features/profile_photos/domain/failures/photo_too_large_failure.dart';
import 'package:client_profile/src/features/profile_photos/domain/repositories/profile_photos_repository.dart';
import 'package:client_profile/src/features/profile_photos/domain/usecases/change_photo_use_case.dart';
import 'package:client_profile/src/features/profile_photos/domain/usecases/open_app_settings_use_case.dart';
import 'package:client_profile/src/features/profile_photos/domain/usecases/remove_photo_use_case.dart';
import 'package:client_profile/src/features/profile_photos/presentation/blocs/profile_photos/profile_photos_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockChange extends Mock implements ChangePhotoUseCase {}

class _MockRemove extends Mock implements RemovePhotoUseCase {}

class _MockSettings extends Mock implements OpenAppSettingsUseCase {}

void main() {
  late _MockChange change;
  late _MockRemove remove;
  late _MockSettings settings;
  late ProfilePhotosBloc bloc;

  setUpAll(() {
    registerFallbackValue(
      ChangePhotoParams(
        source: PhotoSource.library,
        editorTitle: 'x',
        onProgress: (_) {},
      ),
    );
    registerFallbackValue(const NoParams());
  });

  setUp(() {
    change = _MockChange();
    remove = _MockRemove();
    settings = _MockSettings();
    bloc = ProfilePhotosBloc(change, remove, settings);
  });

  tearDown(() => bloc.close());

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  void changeRequested({PhotoSource source = PhotoSource.library}) => bloc.add(
    ProfilePhotosEvent.changeRequested(source: source, editorTitle: 'Crop'),
  );

  test(
    'a change shows progress over the avatar, then "Photo updated"',
    () async {
      when(() => change(any())).thenAnswer((invocation) async {
        final params =
            invocation.positionalArguments.first as ChangePhotoParams;
        params.onProgress(0.5);
        await Future<void>.delayed(const Duration(milliseconds: 10));
        return const Right(PhotoOutcome.updated());
      });
      final states = <ProfilePhotosState>[];
      bloc.stream.listen(states.add);

      changeRequested();
      await Future<void>.delayed(const Duration(milliseconds: 40));

      expect(states.first.changeButton, ButtonStatus.loading);
      expect(states.first.removeButton, ButtonStatus.disabled);
      expect(states.any((s) => s.progress == 0.5), isTrue);
      expect(bloc.state.changeButton, ButtonStatus.enabled);
      expect(bloc.state.removeButton, ButtonStatus.enabled);
      expect(bloc.state.progress, isNull);
      expect(bloc.state.outcome, const PhotoOutcome.updated());
    },
  );

  test('the camera is asked for when the user chose it', () async {
    when(() => change(any())).thenAnswer(
      (_) async => const Right(PhotoOutcome.unchanged()),
    );

    changeRequested(source: PhotoSource.camera);
    await settle();

    final params =
        verify(() => change(captureAny())).captured.single as ChangePhotoParams;
    expect(params.source, PhotoSource.camera);
  });

  test('cancelling the picker changes nothing', () async {
    when(() => change(any())).thenAnswer(
      (_) async => const Right(PhotoOutcome.unchanged()),
    );

    changeRequested();
    await settle();

    expect(bloc.state.changeButton, ButtonStatus.enabled);
    expect(bloc.state.outcome, const PhotoOutcome.unchanged());
    expect(bloc.state.hidden, isFalse);
  });

  test('a failure keeps the reason; denied access has its own state', () async {
    when(() => change(any())).thenAnswer(
      (_) async => const Left(PhotoTooLargeFailure(source: 't')),
    );
    changeRequested();
    await settle();
    expect(bloc.state.outcome, isA<PhotoFailed>());
    final first = bloc.state.outcomeSerial;

    when(() => change(any())).thenAnswer(
      (_) async => const Right(PhotoOutcome.accessDenied()),
    );
    changeRequested();
    await settle();
    expect(bloc.state.outcome, isA<PhotoAccessDenied>());
    expect(bloc.state.outcomeSerial, greaterThan(first));
  });

  test('a second tap while an upload runs is dropped', () async {
    when(() => change(any())).thenAnswer((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 20));
      return const Right(PhotoOutcome.updated());
    });

    changeRequested();
    changeRequested();
    await Future<void>.delayed(const Duration(milliseconds: 60));

    verify(() => change(any())).called(1);
  });

  test('a removal hides the photo at once and says so', () async {
    when(() => remove(any())).thenAnswer((_) async => const Right(unit));

    bloc.add(const ProfilePhotosEvent.removeRequested());
    await settle();

    expect(bloc.state.hidden, isTrue);
    expect(bloc.state.outcome, const PhotoOutcome.removed());
    expect(bloc.state.removeButton, ButtonStatus.enabled);
  });

  test('a failed removal brings the photo back', () async {
    when(() => remove(any())).thenAnswer(
      (_) async => const Left(NoConnectionFailure(source: 't')),
    );

    bloc.add(const ProfilePhotosEvent.removeRequested());
    await settle();

    expect(bloc.state.hidden, isFalse);
    expect(bloc.state.outcome, isA<PhotoFailed>());
  });

  test('Open settings calls its use case', () async {
    when(() => settings(any())).thenAnswer((_) async => const Right(unit));

    bloc.add(const ProfilePhotosEvent.settingsRequested());
    await settle();

    verify(() => settings(any())).called(1);
  });
}
