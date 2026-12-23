import 'package:client_profile/src/features/support_contact/domain/entities/support_contact.dart';
import 'package:client_profile/src/features/support_contact/domain/repositories/support_contact_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The support contact the app was configured with; null when it has none,
/// which hides every way to reach support.
@lazySingleton
class GetSupportContactUseCase extends UseCase<SupportContact?, NoParams> {
  GetSupportContactUseCase(this._source);

  final SupportContactRepository _source;

  @override
  FutureEither<SupportContact?> call(NoParams params) async =>
      (await _source.read()).map(SupportContact.tryParse);
}
