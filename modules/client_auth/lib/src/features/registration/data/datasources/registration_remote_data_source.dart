import 'package:client_auth/src/common/data/models/device_description_model/device_description_model.dart';
import 'package:client_auth/src/features/registration/data/models/consent_grant_model/consent_grant_model.dart';
import 'package:client_auth/src/features/registration/data/models/registration_result_model/registration_result_model.dart';

/// Creates the account of a verified identity.
///
/// A refused request throws an `Exception` (an `ApiException` or a
/// `DioException`) that carries the error code in the error envelope read by
/// `core` (`details.error_code`): `REGISTRATION_TOKEN_INVALID`,
/// `CONSENT_REQUIRED`, `INVALID_DISPLAY_NAME`, `DISPLAY_NAME_NOT_ALLOWED`,
/// `DOCUMENT_VERSION_NOT_CURRENT`, `IDENTITY_ALREADY_REGISTERED` and
/// `RATE_LIMITED` (with the time the request may be repeated).
abstract interface class RegistrationRemoteDataSource {
  /// Registers the identity proved by [registrationToken] under
  /// [displayName], with the [consents] the person gave, and returns the new
  /// session. A real implementation refuses a consent whose version is not
  /// the current one.
  Future<RegistrationResultModel> register({
    required String registrationToken,
    required String displayName,
    required List<ConsentGrantModel> consents,
    required DeviceDescriptionModel device,
  });
}
