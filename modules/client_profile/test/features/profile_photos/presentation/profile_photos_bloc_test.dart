import 'package:client_profile/src/features/profile_photos/domain/entities/photo_kind.dart';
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
      ChangePhotoParams(
        kind: PhotoKind.avatar,
        editorTitle: 'x',
        onProgress: (_) {},
      ),
    );
    registerFallbackValue(PhotoKind.avatar);
    registerFallbackValue(
      const RestorePhotoParams(kind: PhotoKind.avatar, mediaId: 'x'),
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

  void changeRequested(PhotoKind kind) => bloc.add(
    ProfilePhotosEvent.changeRequested(kind: kind, editorTitle: 'Crop'),
  );

  test(
    'a change shows progress over its photo, then "Photo updated"',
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

      changeRequested(PhotoKind.cover);
      await Future<void>.delayed(const Duration(milliseconds: 40));

      expect(states.first.uploading, PhotoKind.cover);
      expect(states.any((s) => s.progress == 0.5), isTrue);
      expect(bloc.state.uploading, isNull);
      expect(bloc.state.progress, isNull);
      expect(bloc.state.outcome, const PhotoOutcome.updated(PhotoKind.cover));
    },
  );

  test('cancelling the picker leaves no message', () async {
    when(() => change(any())).thenAnswer(
      (_) async => const Right(PhotoChangeOutcome.cancelled),
    );

    changeRequested(PhotoKind.avatar);
    await settle();

    expect(bloc.state.uploading, isNull);
    expect(bloc.state.outcome, isNull);
  });

  test('a failure keeps the reason; denied access has its own state', () async {
    when(() => change(any())).thenAnswer(
      (_) async => const Left(PhotoTooLargeFailure(source: 't')),
    );
    changeRequested(PhotoKind.avatar);
    await settle();
    expect(bloc.state.outcome, isA<PhotoFailed>());
    final first = bloc.state.outcomeSerial;

    when(() => change(any())).thenAnswer(
      (_) async => const Left(PhotoAccessDeniedFailure(source: 't')),
    );
    changeRequested(PhotoKind.avatar);
    await settle();
    expect(bloc.state.outcome, isA<PhotoAccessDenied>());
    expect(bloc.state.outcomeSerial, greaterThan(first));
  });

  test('a second tap while an upload runs is dropped', () async {
    when(() => change(any())).thenAnswer((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 20));
      return const Right(PhotoChangeOutcome.changed);
    });

    changeRequested(PhotoKind.avatar);
    changeRequested(PhotoKind.avatar);
    await Future<void>.delayed(const Duration(milliseconds: 60));

    verify(() => change(any())).called(1);
  });

  test('a removal hides the photo at once and offers Undo', () async {
    when(() => remove(any())).thenAnswer((_) async => const Right(unit));

    bloc.add(
      const ProfilePhotosEvent.removeRequested(
        kind: PhotoKind.avatar,
        mediaId: 'm-1',
      ),
    );
    await settle();

    expect(bloc.state.hidden, {PhotoKind.avatar});
    expect(
      bloc.state.outcome,
      const PhotoOutcome.removed(PhotoKind.avatar, 'm-1'),
    );
  });

  test('a failed removal brings the photo back', () async {
    when(() => remove(any())).thenAnswer(
      (_) async => const Left(NoConnectionFailure(source: 't')),
    );

    bloc.add(
      const ProfilePhotosEvent.removeRequested(
        kind: PhotoKind.cover,
        mediaId: 'm-2',
      ),
    );
    await settle();

    expect(bloc.state.hidden, isEmpty);
    expect(bloc.state.outcome, isA<PhotoFailed>());
  });

  test('Undo restores the photo and shows it again (A21)', () async {
    when(() => remove(any())).thenAnswer((_) async => const Right(unit));
    when(() => restore(any())).thenAnswer((_) async => const Right(unit));
    bloc.add(
      const ProfilePhotosEvent.removeRequested(
        kind: PhotoKind.avatar,
        mediaId: 'm-1',
      ),
    );
    await settle();

    bloc.add(
      const ProfilePhotosEvent.undoRequested(
        kind: PhotoKind.avatar,
        mediaId: 'm-1',
      ),
    );
    await settle();

    expect(bloc.state.hidden, isEmpty);
    verify(
      () => restore(
        const RestorePhotoParams(kind: PhotoKind.avatar, mediaId: 'm-1'),
      ),
    ).called(1);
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
