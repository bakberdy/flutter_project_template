import 'dart:async';

import 'package:client_auth/src/common/domain/entities/linked_account.dart';
import 'package:client_auth/src/common/domain/entities/phone_verification_outcome.dart';
import 'package:client_auth/src/features/account_link/domain/usecases/confirm_account_link_use_case.dart';
import 'package:client_auth/src/features/account_link/presentation/blocs/phone_verification_link/phone_verification_link_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockConfirmLink extends Mock implements ConfirmAccountLinkUseCase {}

void main() {
  late _MockConfirmLink confirmLink;
  late PhoneVerificationLinkBloc bloc;
  final link = PhoneLinkRequired(
    linkToken: 'l' * 40,
    linkExpiresAt: DateTime.utc(2026, 12, 10, 12, 10),
    existingAccount: const LinkedAccount(
      userId: 'user-a',
      displayName: 'Aigerim',
      isDeleted: false,
    ),
  );

  setUp(() {
    confirmLink = _MockConfirmLink();
    bloc = PhoneVerificationLinkBloc(confirmLink, link);
    addTearDown(bloc.close);
  });

  test('both buttons start enabled', () {
    expect(bloc.state.confirmButton, ButtonStatus.enabled);
    expect(bloc.state.cancelButton, ButtonStatus.enabled);
  });

  test('confirm loads and disables Cancel, then both are enabled again '
      'after a failure', () async {
    final pending = Completer<Either<Failure, Unit>>();
    when(() => confirmLink(any())).thenAnswer((_) => pending.future);

    bloc.add(const PhoneVerificationLinkEvent.confirmed());
    await pumpEventQueue();
    expect(bloc.state.confirmButton, ButtonStatus.loading);
    expect(bloc.state.cancelButton, ButtonStatus.disabled);

    pending.complete(const Left(NoConnectionFailure(source: 't')));
    await pumpEventQueue();
    expect(bloc.state.status, isA<ErrorStateStatus>());
    expect(bloc.state.confirmButton, ButtonStatus.enabled);
    expect(bloc.state.cancelButton, ButtonStatus.enabled);
  });

  test('a confirmed link disables both buttons', () async {
    when(() => confirmLink(any())).thenAnswer((_) async => const Right(unit));

    bloc.add(const PhoneVerificationLinkEvent.confirmed());
    await pumpEventQueue();

    verify(() => confirmLink(link.linkToken)).called(1);
    expect(bloc.state.status, const StateStatus.success());
    expect(bloc.state.confirmButton, ButtonStatus.disabled);
    expect(bloc.state.cancelButton, ButtonStatus.disabled);
  });
}
