import 'package:client_profile/src/common/domain/link_not_opened_failure.dart';
import 'package:client_profile/src/features/support_contact/domain/entities/support_contact.dart';
import 'package:client_profile/src/features/support_contact/domain/repositories/support_contact_repository.dart';
import 'package:client_profile/src/features/support_contact/domain/usecases/get_support_contact_use_case.dart';
import 'package:client_profile/src/features/support_contact/domain/usecases/open_support_contact_use_case.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart' hide id;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSource extends Mock implements SupportContactRepository {}

SupportContactRepository _source(String? value) {
  final source = _MockSource();
  when(source.read).thenAnswer((_) async => Right(value));
  return source;
}

void main() {
  test('getting the contact parses the configured value', () async {
    final result = await GetSupportContactUseCase(
      _source('help@example.com'),
    )(const NoParams());

    expect(result.getOrElse(() => null)?.label, 'help@example.com');
  });

  test('getting the contact gives null when none is configured', () async {
    final result = await GetSupportContactUseCase(_source(null))(
      const NoParams(),
    );

    expect(result, const Right<Failure, SupportContact?>(null));
  });

  test('opening hands the contact link to the launcher', () async {
    const links = {
      'help@example.com': 'mailto:help@example.com',
      '+1 202 555 0100': 'tel:+12025550100',
      'https://example.com/help': 'https://example.com/help',
    };
    for (final MapEntry(key: value, value: link) in links.entries) {
      final launcher = FakeExternalLinkRepository();

      final result = await OpenSupportContactUseCase(_source(value), launcher)(
        const NoParams(),
      );

      expect(result.isRight(), isTrue, reason: value);
      expect(launcher.opened, [Uri.parse(link)], reason: value);
    }
  });

  test('a contact with any other link fails and opens nothing', () async {
    for (final value in [
      'http://example.com/help',
      'javascript:alert(1)',
      'intent://example.com/#Intent;scheme=https;package=com.example;end',
      'file:///etc/hosts',
      'exampleapp://open',
      'https:///help',
      'https:help',
    ]) {
      final launcher = FakeExternalLinkRepository();

      final result = await OpenSupportContactUseCase(_source(value), launcher)(
        const NoParams(),
      );

      expect(
        result.fold((failure) => failure, (_) => null),
        isA<LinkNotOpenedFailure>(),
        reason: value,
      );
      expect(launcher.opened, isEmpty, reason: value);
    }
  });

  test('opening without a contact fails and opens nothing', () async {
    final launcher = FakeExternalLinkRepository();

    final result = await OpenSupportContactUseCase(_source(null), launcher)(
      const NoParams(),
    );

    expect(
      result.fold((failure) => failure, (_) => null),
      isA<LinkNotOpenedFailure>(),
    );
    expect(launcher.opened, isEmpty);
  });

  test('a link the system cannot open is a failure', () async {
    final launcher = FakeExternalLinkRepository()..canOpen = false;

    final result = await OpenSupportContactUseCase(
      _source('help@example.com'),
      launcher,
    )(const NoParams());

    expect(result.isLeft(), isTrue);
  });
}
