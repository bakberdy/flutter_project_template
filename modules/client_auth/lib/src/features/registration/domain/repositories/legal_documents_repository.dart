import 'package:client_auth/src/features/registration/domain/entities/consent_document.dart';
import 'package:core/core.dart';

/// The consents the registration asks for.
abstract interface class LegalDocumentsRepository {
  /// The current consents with titles in [languageCode] (`ru`, `kk` or
  /// `en`).
  FutureEither<List<ConsentDocument>> currentConsents({
    required String languageCode,
  });
}
