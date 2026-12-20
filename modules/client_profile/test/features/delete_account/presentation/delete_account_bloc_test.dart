import 'dart:async';

import 'package:client_profile/src/features/delete_account/domain/entities/deletion_preview.dart';
import 'package:client_profile/src/features/delete_account/domain/entities/deletion_reason.dart';
import 'package:client_profile/src/features/delete_account/domain/usecases/load_deletion_preview_use_case.dart';
import 'package:client_profile/src/features/delete_account/domain/usecases/submit_account_deletion_use_case.dart';
import 'package:client_profile/src/features/delete_account/presentation/blocs/delete_account/delete_account_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/deletion_fixtures.dart';

class _MockLoad extends Mock implements LoadDeletionPreviewUseCase {}

class _MockSubmit extends Mock implements SubmitAccountDeletionUseCase {}

void main() {
  late _MockLoad load;
  late _MockSubmit submit;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(DeletionReason.userRequest);
  });

  setUp(() {
    load = _MockLoad();
    submit = _MockSubmit();
    when(() => load(any())).thenAnswer((_) async => const Right(preview));
    when(() => submit(any())).thenAnswer((_) async => Right(requested));
  });

  DeleteAccountBloc build([
    DeletionReason reason = DeletionReason.userRequest,
  ]) {
    final bloc = DeleteAccountBloc(reason, load, submit);
    addTearDown(bloc.close);
    return bloc;
  }

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test('started loads the consequences', () async {
    final bloc = build()..add(const DeleteAccountEvent.started());
    await settle();

    expect(bloc.state.preview, preview);
    expect(bloc.state.requested, isNull);
    expect(bloc.state.deleteButton, ButtonStatus.enabled);
  });

  test('a failed preview shows the error; Retry loads again', () async {
    when(
      () => load(any()),
    ).thenAnswer((_) async => const Left(NoConnectionFailure(source: 't')));
    final bloc = build()..add(const DeleteAccountEvent.started());
    await settle();
    expect(bloc.state.status, isA<ErrorStateStatus>());
    expect(bloc.state.deleteButton, ButtonStatus.disabled);

    when(() => load(any())).thenAnswer((_) async => const Right(preview));
    bloc.add(const DeleteAccountEvent.retried());
    await settle();
    expect(bloc.state.preview, preview);
  });

  test('Retry loads with the failure on screen', () async {
    when(
      () => load(any()),
    ).thenAnswer((_) async => const Left(NoConnectionFailure(source: 't')));
    final bloc = build()..add(const DeleteAccountEvent.started());
    await settle();

    final pending = Completer<Either<Failure, DeletionPreview>>();
    when(() => load(any())).thenAnswer((_) => pending.future);
    bloc.add(const DeleteAccountEvent.retried());
    await settle();
    expect(bloc.state.retryButton, ButtonStatus.loading);
    expect(bloc.state.status, isA<ErrorStateStatus>());

    pending.complete(const Right(preview));
    await settle();
    expect(bloc.state.retryButton, ButtonStatus.enabled);
    expect(bloc.state.status.isSuccess, isTrue);
  });

  test('nothing is requested before the consequences are loaded', () async {
    build().add(const DeleteAccountEvent.confirmed());
    await settle();

    verifyNever(() => submit(any()));
  });

  test('confirming requests the deletion with the reason', () async {
    final bloc = build(DeletionReason.consentWithdrawn)
      ..add(const DeleteAccountEvent.started());
    await settle();

    bloc.add(const DeleteAccountEvent.confirmed());
    await settle();

    expect(bloc.state.requested, requested);
    expect(bloc.state.deleteButton, ButtonStatus.disabled);
    verify(() => submit(DeletionReason.consentWithdrawn)).called(1);
  });

  test('a failed request keeps the screen and can be repeated', () async {
    when(
      () => submit(any()),
    ).thenAnswer((_) async => const Left(NoConnectionFailure(source: 't')));
    final bloc = build()..add(const DeleteAccountEvent.started());
    await settle();

    bloc.add(const DeleteAccountEvent.confirmed());
    await settle();
    expect(bloc.state.status, isA<ErrorStateStatus>());
    expect(bloc.state.deleteButton, ButtonStatus.enabled);
    expect(bloc.state.requested, isNull);

    when(() => submit(any())).thenAnswer((_) async => Right(requested));
    bloc.add(const DeleteAccountEvent.confirmed());
    await settle();
    expect(bloc.state.requested, requested);
  });

  test('a second confirmation while the request runs is dropped', () async {
    when(() => submit(any())).thenAnswer((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 20));
      return Right(requested);
    });
    final bloc = build()..add(const DeleteAccountEvent.started());
    await settle();

    bloc
      ..add(const DeleteAccountEvent.confirmed())
      ..add(const DeleteAccountEvent.confirmed());
    await settle();
    expect(bloc.state.deleteButton, ButtonStatus.loading);
    expect(bloc.state.cancelButton, ButtonStatus.disabled);
    await Future<void>.delayed(const Duration(milliseconds: 60));

    verify(() => submit(any())).called(1);
    expect(bloc.state.cancelButton, ButtonStatus.enabled);
  });
}
