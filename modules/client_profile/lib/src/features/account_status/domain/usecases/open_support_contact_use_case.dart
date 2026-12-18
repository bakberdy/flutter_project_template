import 'package:client_profile/src/common/domain/external_link_launcher.dart';
import 'package:client_profile/src/common/domain/link_not_opened_failure.dart';
import 'package:client_profile/src/common/domain/support_contact.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Opens the support contact in the mail app, the browser or the phone app.
/// Fails with `LinkNotOpenedFailure` when the app has no contact or the
/// system could not open it.
@lazySingleton
class OpenSupportContactUseCase extends UseCase<Unit, NoParams> {
  OpenSupportContactUseCase(this._source, this._launcher);

  final SupportContactSource _source;
  final ExternalLinkLauncher _launcher;

  @override
  FutureEither<Unit> call(NoParams params) async {
    final value = await _source.read();
    final contact = value.fold<SupportContact?>(
      (_) => null,
      SupportContact.tryParse,
    );
    if (contact == null) {
      return Left(LinkNotOpenedFailure(source: '$runtimeType'));
    }
    return _launcher.open(contact.uri);
  }
}
