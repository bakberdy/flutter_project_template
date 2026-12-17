import 'package:client_profile/src/features/profile_photos/domain/failures/photo_access_denied_failure.dart';
import 'package:client_profile/src/features/profile_photos/domain/failures/photo_too_large_failure.dart';
import 'package:client_profile/src/features/profile_photos/domain/usecases/change_photo_use_case.dart';
import 'package:client_profile/src/features/profile_photos/domain/usecases/describe_photo_use_case.dart';
import 'package:client_profile/src/features/profile_photos/domain/usecases/open_app_settings_use_case.dart';
import 'package:client_profile/src/features/profile_photos/domain/usecases/remove_photo_use_case.dart';
import 'package:client_profile/src/features/profile_photos/domain/usecases/restore_photo_use_case.dart';
import 'package:client_profile/src/features/profile_photos/presentation/blocs/profile_photos/profile_photos_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockChange extends Mock implements ChangePhotoUseCase {}

class _MockDescribe extends Mock implements DescribePhotoUseCase {}

class _MockRemove extends Mock implements RemovePhotoUseCase {}

class _MockRestore extends Mock implements RestorePhotoUseCase {}

class _MockSettings extends Mock implements OpenAppSettingsUseCase {}

void main() {
  late _MockChange change;
  late _MockDescribe describe;
  late _MockRemove remove;
  late _MockRestore restore;
  late _MockSettings settings;
  late ProfilePhotosBloc bloc;

  setUpAll(() {
    registerFallbackValue(
      ChangePhotoParams(editorTitle: 'x', onProgress: (_) {}),
    );
    registerFallbackValue(const DescribePhotoParams(mediaId: 'x', text: 'x'));
    registerFallbackValue(const NoParams());
  });

  setUp(() {
    change = _MockChange();
    describe = _MockDescribe();
    remove = _MockRemove();
    restore = _MockRestore();
    settings = _MockSettings();
    bloc = ProfilePhotosBloc(change, describe, remove, restore, settings);
  });

  tearDown(() => bloc.close());

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  void changeRequested() =>
      bloc.add(const ProfilePhotosEvent.changeRequested(editorTitle: 'Crop'));

  test(
    'a change shows progress over the avatar, then "Photo updated"',
    () async {
      when(() => change(any())).thenAnswer((invocation) async {
        final params =
            invocation.positionalArguments.first as ChangePhotoParams;
        params.onProgress(0.5);
        await Future<void>.delayed(const Duration(milliseconds: 10));
        return const Right(PhotoChangeOutcome.changed);
      });
      final states = <ProfilePhotosState>[];
      bloc.stream.listen(states.add);

      changeRequested();
      await Future<void>.delayed(const Duration(milliseconds: 40));

      expect(states.first.uploading, isTrue);
      expect(states.any((s) => s.progress == 0.5), isTrue);
      expect(bloc.state.uploading, isFalse);
      expect(bloc.state.progress, isNull);
      expect(bloc.state.outcome, const PhotoOutcome.updated());
    },
  );

  test('cancelling the picker leaves no message', () async {
    when(() => change(any())).thenAnswer(
      (_) async => const Right(PhotoChangeOutcome.cancelled),
    );

    changeRequested();
    await settle();

    expect(bloc.state.uploading, isFalse);
    expect(bloc.state.outcome, isNull);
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
      (_) async => const Left(PhotoAccessDeniedFailure(source: 't')),
    );
    changeRequested();
    await settle();
    expect(bloc.state.outcome, isA<PhotoAccessDenied>());
    expect(bloc.state.outcomeSerial, greaterThan(first));
  });

  test('a second tap while an upload runs is dropped', () async {
    when(() => change(any())).thenAnswer((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 20));
      return const Right(PhotoChangeOutcome.changed);
    });

    changeRequested();
    changeRequested();
    await Future<void>.delayed(const Duration(milliseconds: 60));

    verify(() => change(any())).called(1);
  });

  test('a removal hides the photo at once and offers Undo', () async {
    when(() => remove(any())).thenAnswer((_) async => const Right(unit));

    bloc.add(
      const ProfilePhotosEvent.removeRequested(
        mediaId: 'm-1',
      ),
    );
    await settle();

    expect(bloc.state.hidden, isTrue);
    expect(
      bloc.state.outcome,
      const PhotoOutcome.removed('m-1'),
    );
  });

  test('a failed removal brings the photo back', () async {
    when(() => remove(any())).thenAnswer(
      (_) async => const Left(NoConnectionFailure(source: 't')),
    );

    bloc.add(
      const ProfilePhotosEvent.removeRequested(
        mediaId: 'm-2',
      ),
    );
    await settle();

    expect(bloc.state.hidden, isFalse);
    expect(bloc.state.outcome, isA<PhotoFailed>());
  });

  test('Undo restores the photo and shows it again', () async {
    when(() => remove(any())).thenAnswer((_) async => const Right(unit));
    when(() => restore(any())).thenAnswer((_) async => const Right(unit));
    bloc.add(
      const ProfilePhotosEvent.removeRequested(
        mediaId: 'm-1',
      ),
    );
    await settle();

    bloc.add(
      const ProfilePhotosEvent.undoRequested(
        mediaId: 'm-1',
      ),
    );
    await settle();

    expect(bloc.state.hidden, isFalse);
    verify(() => restore('m-1')).called(1);
  });

  test('describing saves the text and says so', () async {
    when(() => describe(any())).thenAnswer((_) async => const Right(unit));

    bloc.add(
      const ProfilePhotosEvent.describeRequested(mediaId: 'm-1', text: 'Me'),
    );
    await settle();

    expect(bloc.state.outcome, const PhotoOutcome.described());
  });

  test('Open settings calls its use case', () async {
    when(() => settings(any())).thenAnswer((_) async => const Right(unit));

    bloc.add(const ProfilePhotosEvent.settingsRequested());
    await settle();

    verify(() => settings(any())).called(1);
  });
}
