import 'package:client_profile/src/common/domain/link_not_opened_failure.dart';
import 'package:client_profile/src/common/domain/repositories/external_link_repository.dart';
import 'package:client_profile/src/features/support_contact/domain/entities/support_contact.dart';
import 'package:client_profile/src/features/support_contact/domain/repositories/support_contact_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Opens the support contact in the mail app, the browser or the phone app:
/// only `mailto`, `tel` and `https` with a host are opened. Fails with
/// `LinkNotOpenedFailure` when the app has no such contact or the system could
/// not open it.
@lazySingleton
class OpenSupportContactUseCase extends UseCase<Unit, NoParams> {
  OpenSupportContactUseCase(this._source, this._launcher);

  final SupportContactRepository _source;
  final ExternalLinkRepository _launcher;

  @override
  FutureEither<Unit> call(NoParams params) async {
    final value = await _source.read();
    final contact = value.fold<SupportContact?>(
      (_) => null,
      SupportContact.tryParse,
    );
    if (contact == null || !_allowed(contact.uri)) {
      return Left(LinkNotOpenedFailure(source: '$runtimeType'));
    }
    return _launcher.open(contact.uri);
  }

  static bool _allowed(Uri url) => switch (url.scheme) {
    'mailto' || 'tel' => true,
    'https' => url.host.isNotEmpty,
    _ => false,
  };
}
