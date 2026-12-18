import 'package:client_profile/src/common/domain/support_contact.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Reads the support contact from the build configuration: the value of
/// `SUPPORT_CONTACT` passed with the other `--dart-define` values.
@Singleton(as: SupportContactSource)
class EnvSupportContactSource implements SupportContactSource {
  const EnvSupportContactSource();

  @override
  FutureEither<String?> read() async =>
      const Right(String.fromEnvironment('SUPPORT_CONTACT'));
}
