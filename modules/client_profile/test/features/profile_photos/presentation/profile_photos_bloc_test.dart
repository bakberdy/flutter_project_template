import 'dart:async';

import 'package:client_profile/src/features/profile_photos/domain/entities/photo_outcome.dart';
import 'package:client_profile/src/features/profile_photos/domain/failures/photo_too_large_failure.dart';
import 'package:client_profile/src/features/profile_photos/domain/repositories/profile_photos_repository.dart';
import 'package:client_profile/src/features/profile_photos/domain/usecases/change_photo_use_case.dart';
import 'package:client_profile/src/features/profile_photos/domain/usecases/remove_photo_use_case.dart';
import 'package:client_profile/src/features/profile_photos/presentation/blocs/profile_photos/profile_photos_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockChange extends Mock implements ChangePhotoUseCase {}

class _MockRemove extends Mock implements RemovePhotoUseCase {}

void main() {
  late _MockChange change;
  late _MockRemove remove;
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
    bloc = ProfilePhotosBloc(change, remove);
  });

  tearDown(() => bloc.close());

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  void changeRequested({PhotoSource source = PhotoSource.library}) => bloc.add(
    ProfilePhotosEvent.changeRequested(source: source, editorTitle: 'Crop'),
  );

  test(
    'a change shows progress over the avatar, then "Photo updated"',
    () async {
      final pending = Completer<Either<Failure, PhotoOutcome>>();
      when(() => change(any())).thenAnswer((invocation) {
        final params =
            invocation.positionalArguments.first as ChangePhotoParams;
        params.onProgress(0.5);
        return pending.future;
      });
      final states = <ProfilePhotosState>[];
      bloc.stream.listen(states.add);

      changeRequested();
      await bloc.stream.firstWhere((s) => s.progress != null);
      pending.complete(const Right(PhotoOutcome.updated()));
      await bloc.stream.firstWhere((s) => s.outcome != null);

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
    final pending = Completer<Either<Failure, PhotoOutcome>>();
    when(() => change(any())).thenAnswer((_) => pending.future);

    changeRequested();
    changeRequested();
    await settle();
    pending.complete(const Right(PhotoOutcome.updated()));
    await bloc.stream.firstWhere((s) => s.outcome != null);
    // A tap that only waited for the upload would start a second one now.
    await settle();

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

  test(
    'Remove loads while it runs, with Change off, then both are enabled',
    () async {
      final pending = Completer<Either<Failure, Unit>>();
      when(() => remove(any())).thenAnswer((_) => pending.future);

      bloc.add(const ProfilePhotosEvent.removeRequested());
      await settle();
      expect(bloc.state.removeButton, ButtonStatus.loading);
      expect(bloc.state.changeButton, ButtonStatus.disabled);

      pending.complete(const Left(NoConnectionFailure(source: 't')));
      await settle();
      expect(bloc.state.removeButton, ButtonStatus.enabled);
      expect(bloc.state.changeButton, ButtonStatus.enabled);
    },
  );

  test('a failed removal brings the photo back', () async {
    when(() => remove(any())).thenAnswer(
      (_) async => const Left(NoConnectionFailure(source: 't')),
    );

    bloc.add(const ProfilePhotosEvent.removeRequested());
    await settle();

    expect(bloc.state.hidden, isFalse);
    expect(bloc.state.outcome, isA<PhotoFailed>());
  });
}
