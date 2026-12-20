import 'package:client_auth/src/common/domain/entities/phone_number.dart';
import 'package:client_auth/src/common/domain/failures/invalid_phone_number_failure.dart';
import 'package:client_auth/src/features/phone_verification/domain/usecases/request_phone_verification_code_use_case.dart';
import 'package:client_auth/src/features/phone_verification/presentation/blocs/phone_verification_phone/phone_verification_phone_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRequestCode extends Mock
    implements RequestPhoneVerificationCodeUseCase {}

const _phone = PhoneNumber(
  dialCode: '+7',
  nationalNumber: '7011234567',
  nationalLength: 10,
);

void main() {
  late _MockRequestCode requestCode;
  late PhoneVerificationPhoneBloc bloc;

  setUpAll(() => registerFallbackValue(_phone));

  setUp(() {
    requestCode = _MockRequestCode();
    bloc = PhoneVerificationPhoneBloc(requestCode);
    addTearDown(bloc.close);
  });

  test('the device region picks the country of the field', () async {
    bloc.add(const PhoneVerificationPhoneEvent.started(region: 'KZ'));
    await pumpEventQueue();

    expect(bloc.state.country, DsCountry.kazakhstan);
  });

  test('Get code sends the number of the picked country', () async {
    when(() => requestCode(any())).thenAnswer(
      (_) async => const Left(NoConnectionFailure(source: 't')),
    );

    bloc
      ..add(const PhoneVerificationPhoneEvent.countryChanged(DsCountry.russia))
      ..add(const PhoneVerificationPhoneEvent.numberChanged('701 123 45 67'))
      ..add(const PhoneVerificationPhoneEvent.submitted());
    await pumpEventQueue();

    verify(() => requestCode(_phone)).called(1);
    expect(bloc.state.status, isA<ErrorStateStatus>());
    expect(bloc.state.number.isInvalid, isFalse);
    expect(bloc.state.getCodeButton, ButtonStatus.enabled);
  });

  test(
    'a refused number marks the field until the country or number changes',
    () async {
      when(() => requestCode(any())).thenAnswer(
        (_) async => const Left(InvalidPhoneNumberFailure(source: 't')),
      );

      bloc
        ..add(const PhoneVerificationPhoneEvent.numberChanged('70'))
        ..add(const PhoneVerificationPhoneEvent.submitted());
      await pumpEventQueue();
      expect(bloc.state.number.failure, isA<InvalidPhoneNumberFailure>());

      bloc.add(
        const PhoneVerificationPhoneEvent.countryChanged(DsCountry.kazakhstan),
      );
      await pumpEventQueue();
      expect(bloc.state.number.isInvalid, isFalse);
      expect(bloc.state.number.value, '70');
      expect(bloc.state.status, const StateStatus.initial());
    },
  );
}
