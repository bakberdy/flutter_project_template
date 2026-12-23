import 'package:client_profile/src/features/support_contact/domain/entities/support_contact.dart';
import 'package:client_profile/src/features/support_contact/domain/usecases/get_support_contact_use_case.dart';
import 'package:client_profile/src/features/support_contact/domain/usecases/open_support_contact_use_case.dart';
import 'package:client_profile/src/features/support_contact/presentation/blocs/support_contact/support_contact_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockGet extends Mock implements GetSupportContactUseCase {}

class _MockOpen extends Mock implements OpenSupportContactUseCase {}

void main() {
  late _MockGet get;
  late _MockOpen open;
  final contact = SupportContact.tryParse('help@example.com');
  const failure = InvalidResponseFailure(source: 'test');

  setUpAll(() => registerFallbackValue(const NoParams()));

  setUp(() {
    get = _MockGet();
    open = _MockOpen();
    when(() => get(any())).thenAnswer((_) async => Right(contact));
  });

  Future<SupportContactBloc> started() async {
    final bloc = SupportContactBloc(get, open)
      ..add(const SupportContactEvent.started());
    await bloc.stream.firstWhere((state) => state.status.isSuccess);
    return bloc;
  }

  test('a loaded contact enables its button', () async {
    final bloc = await started();
    expect(bloc.state.contact, contact);
    expect(bloc.state.contactButton, ButtonStatus.enabled);
    await bloc.close();
  });

  test(
    'without a contact the button stays disabled and no error shows',
    () async {
      when(() => get(any())).thenAnswer((_) async => const Left(failure));
      final bloc = await started();
      expect(bloc.state.contact, isNull);
      expect(bloc.state.contactButton, ButtonStatus.disabled);
      await bloc.close();
    },
  );

  test('opening loads the button, then enables it again', () async {
    when(() => open(any())).thenAnswer((_) async => const Right(unit));
    final bloc = await started();
    final states = bloc.stream.take(2).toList();

    bloc.add(const SupportContactEvent.contactPressed());

    expect((await states).map((state) => state.contactButton), [
      ButtonStatus.loading,
      ButtonStatus.enabled,
    ]);
    expect(bloc.state.status, const StateStatus.success());
    await bloc.close();
  });

  test('a failed open enables the button and reports the failure', () async {
    when(() => open(any())).thenAnswer((_) async => const Left(failure));
    final bloc = await started();
    final states = bloc.stream.take(2).toList();

    bloc.add(const SupportContactEvent.contactPressed());

    final last = (await states).last;
    expect(last.contactButton, ButtonStatus.enabled);
    expect(last.status, const StateStatus.error(failure));
    await bloc.close();
  });
}
