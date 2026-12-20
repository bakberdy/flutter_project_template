import 'package:client_profile/src/common/domain/link_not_opened_failure.dart';
import 'package:client_profile/src/common/domain/support_contact.dart';
import 'package:client_profile/src/features/support_contact/domain/usecases/get_support_contact_use_case.dart';
import 'package:client_profile/src/features/support_contact/domain/usecases/open_support_contact_use_case.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart' hide id;
import 'package:flutter_test/flutter_test.dart';

class _Source implements SupportContactSource {
  _Source(this.value);

  final String? value;

  @override
  FutureEither<String?> read() async => Right(value);
}

void main() {
  test('getting the contact parses the configured value', () async {
    final result = await GetSupportContactUseCase(
      _Source('help@example.com'),
    )(const NoParams());

    expect(result.getOrElse(() => null)?.label, 'help@example.com');
  });

  test('getting the contact gives null when none is configured', () async {
    final result = await GetSupportContactUseCase(_Source(null))(
      const NoParams(),
    );

    expect(result, const Right<Failure, SupportContact?>(null));
  });

  test('opening hands the contact link to the launcher', () async {
    final launcher = FakeExternalLinkLauncher();

    final result = await OpenSupportContactUseCase(
      _Source('help@example.com'),
      launcher,
    )(const NoParams());

    expect(result.isRight(), isTrue);
    expect(launcher.opened, [Uri.parse('mailto:help@example.com')]);
  });

  test('opening without a contact fails and opens nothing', () async {
    final launcher = FakeExternalLinkLauncher();

    final result = await OpenSupportContactUseCase(_Source(null), launcher)(
      const NoParams(),
    );

    expect(
      result.fold((failure) => failure, (_) => null),
      isA<LinkNotOpenedFailure>(),
    );
    expect(launcher.opened, isEmpty);
  });

  test('a link the system cannot open is a failure', () async {
    final launcher = FakeExternalLinkLauncher()..canOpen = false;

    final result = await OpenSupportContactUseCase(
      _Source('help@example.com'),
      launcher,
    )(const NoParams());

    expect(result.isLeft(), isTrue);
  });
}
