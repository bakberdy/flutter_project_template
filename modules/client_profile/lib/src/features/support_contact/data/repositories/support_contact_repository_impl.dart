import 'package:client_profile/src/features/support_contact/domain/repositories/support_contact_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Reads the support contact from the build configuration: the value of
/// `SUPPORT_CONTACT` passed with the other `--dart-define` values.
@Singleton(as: SupportContactRepository)
class SupportContactRepositoryImpl implements SupportContactRepository {
  const SupportContactRepositoryImpl();

  @override
  FutureEither<String?> read() async =>
      const Right(String.fromEnvironment('SUPPORT_CONTACT'));
}
