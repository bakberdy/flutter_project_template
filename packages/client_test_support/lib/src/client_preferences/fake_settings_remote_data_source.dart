// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_preferences/src/features/user_preferences/data/api/settings_api.dart';
import 'package:client_preferences/src/features/user_preferences/data/datasources/settings_remote_data_source.dart';
import 'package:client_test_support/src/testing/client_api_error.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';

/// The user-settings and consents store of the server
/// (`users_get_settings`, `users_update_settings`, `users_get_consents`,
/// `users_record_consent`; BRQ-02 S4, R6, R11, BRQ-10 S2, R3).
///
/// It plays the server's rules:
/// - every operation needs a live session: a guest gets 401, and so does a
///   deletion-pending or deleted account (its sessions are revoked, BRQ-02
///   R7); a suspended or banned account keeps a restricted session in which
///   settings stay readable and writable;
/// - C1 (the registration consent) cannot be changed here: 422
///   `CONSENT_NOT_WITHDRAWABLE` (withdrawing it is the account deletion,
///   BRQ-02 A7);
/// - granting C2 or C5 must carry the document versions in force (BRQ-02
///   R6): 422 `VALIDATION_ERROR` without documents, 422
///   `CONSENT_VERSION_MISMATCH` when the documents are not the ones in force;
/// - every recorded change keeps its timestamp, documents and method.
///
/// Defaults of a new account (BRQ-10 AC6): C1 given, C2 and C5 off, the
/// personalized feed on, the interface language "system".
///
/// Other workers (for example the notifications worker, whose settings screen
/// shows the marketing opt-in) seed the store through [seed] or
/// [seedMarketingOptIn] and read it back through [consent],
/// [recordedConsents] and [settingsUpdates].
class FakeSettingsRemoteDataSource implements SettingsRemoteDataSource {
  FakeSettingsRemoteDataSource(this._session);

  final ClientViewerSession _session;

  /// `GET /v1/users/me/settings`.
  static const getSettingsOp = 'settings.getSettings';

  /// `PATCH /v1/users/me/settings` (interface language and feed mode).
  static const updateSettingsOp = 'settings.updateSettings';

  /// `GET /v1/users/me/consents`.
  static const getConsentsOp = 'settings.getConsents';

  /// `POST /v1/users/me/consents` (a consent change).
  static const recordConsentOp = 'settings.recordConsent';

  /// The document versions in force, per consent (BRQ-02 R6).
  static const personalDataDocument = (
    type: LegalDocumentType.personalDataConsent,
    version: '1.0',
  );
  static const locationDocument = (
    type: LegalDocumentType.consentC2Location,
    version: '1.0',
  );
  static const marketingDocument = (
    type: LegalDocumentType.consentC5Marketing,
    version: '1.2',
  );

  UserInterfaceLanguage _interfaceLanguage = UserInterfaceLanguage.system;
  UserFeedMode _feedMode = UserFeedMode.personalized;
  final UserConsentState _c1 = _state(personalDataDocument, granted: true);
  UserConsentState _c2 = _state(locationDocument, granted: false);
  UserConsentState _c5 = _state(marketingDocument, granted: false);

  final List<UserConsentRequest> _recorded = [];
  final List<UserSettingsUpdateRequest> _updates = [];

  /// The interface language the server holds.
  UserInterfaceLanguage get interfaceLanguage => _interfaceLanguage;

  /// The feed mode the server holds.
  UserFeedMode get feedMode => _feedMode;

  /// The consent of [type] as the server holds it now.
  UserConsentState consent(UserConsentType type) => switch (type) {
    UserConsentType.c1 => _c1,
    UserConsentType.c2 => _c2,
    UserConsentType.c5 => _c5,
  };

  /// Every consent change that reached the server, oldest first.
  List<UserConsentRequest> get recordedConsents => List.unmodifiable(_recorded);

  /// Every settings update that reached the server, oldest first.
  List<UserSettingsUpdateRequest> get settingsUpdates =>
      List.unmodifiable(_updates);

  /// Puts the store in a given state (a seed). C1 stays given.
  ///
  /// [marketingResetForTextChange] is BRQ-10 A8: C5 was closed because its
  /// text changed materially (it is off and says so).
  void seed({
    bool location = false,
    bool marketing = false,
    bool marketingResetForTextChange = false,
    bool feedPersonalized = true,
    UserInterfaceLanguage interfaceLanguage = UserInterfaceLanguage.system,
  }) {
    _c2 = _state(locationDocument, granted: location);
    _c5 = _state(
      marketingDocument,
      granted: marketing,
      resetDueToTextChange: marketingResetForTextChange && !marketing,
    );
    _feedMode = feedPersonalized
        ? UserFeedMode.personalized
        : UserFeedMode.nonPersonalized;
    _interfaceLanguage = interfaceLanguage;
  }

  /// Seeds the marketing opt-in (C5, BRQ-10 S2) on or off and keeps the rest
  /// of the store as it is.
  void seedMarketingOptIn({bool granted = true}) {
    _c5 = _state(marketingDocument, granted: granted);
  }

  static UserConsentState _state(
    ({LegalDocumentType type, String version}) document, {
    required bool granted,
    bool resetDueToTextChange = false,
  }) => UserConsentState(
    granted: granted,
    resetDueToTextChange: resetDueToTextChange,
    documents: [
      UserDocumentVersion(
        documentType: document.type,
        version: document.version,
      ),
    ],
    changedAt: null,
    method: null,
  );

  void _requireSession(String path, {String method = 'GET'}) {
    final viewer = _session.viewer;
    final alive =
        viewer.isSignedIn &&
        viewer.status != ClientAccountStatus.deletionPending &&
        viewer.status != ClientAccountStatus.deleted;
    if (alive) return;
    throw fakeClientApiError(
      path: path,
      method: method,
      statusCode: 401,
      errorCode: 'UNAUTHORIZED',
    );
  }

  UserSettingsResponse _settings() => UserSettingsResponse(
    interfaceLanguage: _interfaceLanguage,
    // "System" follows the device; the default is Russian (BRQ-02 R11).
    effectiveLanguage: switch (_interfaceLanguage) {
      UserInterfaceLanguage.kk => Language.kk,
      UserInterfaceLanguage.en => Language.en,
      _ => Language.ru,
    },
    feedMode: _feedMode,
  );

  UserConsentsResponse _consentsResponse() => UserConsentsResponse(
    c1: _c1,
    c2: _c2,
    c5: _c5,
    marketingMaxSendsPer7Days:
        UserConsentsResponseMarketingMaxSendsPer7Days.field2,
    pendingConsents: const [],
  );

  @override
  Future<UserSettingsResponse> getSettings() async {
    await FakeCallControl.instance.enter(getSettingsOp);
    _requireSession('/v1/users/me/settings');
    return _settings();
  }

  @override
  Future<UserSettingsResponse> updateSettings(
    UserSettingsUpdateRequest request,
  ) async {
    await FakeCallControl.instance.enter(updateSettingsOp);
    _requireSession('/v1/users/me/settings', method: 'PATCH');
    _updates.add(request);
    _interfaceLanguage = request.interfaceLanguage ?? _interfaceLanguage;
    _feedMode = request.feedMode ?? _feedMode;
    return _settings();
  }

  @override
  Future<UserConsentsResponse> getConsents() async {
    await FakeCallControl.instance.enter(getConsentsOp);
    _requireSession('/v1/users/me/consents');
    return _consentsResponse();
  }

  @override
  Future<UserConsentsResponse> recordConsent(UserConsentRequest request) async {
    await FakeCallControl.instance.enter(recordConsentOp);
    const path = '/v1/users/me/consents';
    _requireSession(path, method: 'POST');
    if (request.consentType == UserConsentType.c1) {
      throw fakeClientApiError(
        path: path,
        method: 'POST',
        statusCode: 422,
        errorCode: 'CONSENT_NOT_WITHDRAWABLE',
      );
    }
    final inForce = consent(request.consentType).documents;
    if (request.granted) {
      if (request.documents.isEmpty) {
        throw fakeClientApiError(
          path: path,
          method: 'POST',
          statusCode: 422,
          errorCode: 'VALIDATION_ERROR',
        );
      }
      final matches =
          request.documents.length == inForce.length &&
          [
            for (final document in request.documents)
              inForce.any(
                (inForceDocument) =>
                    inForceDocument.documentType == document.documentType &&
                    inForceDocument.version == document.version,
              ),
          ].every((matched) => matched);
      if (!matches) {
        throw fakeClientApiError(
          path: path,
          method: 'POST',
          statusCode: 422,
          errorCode: 'CONSENT_VERSION_MISMATCH',
        );
      }
    }
    _recorded.add(request);
    final updated = UserConsentState(
      granted: request.granted,
      resetDueToTextChange: false,
      documents: inForce,
      changedAt: _session.now(),
      method: UserConsentMethod.fromJson(request.method.toJson()),
    );
    switch (request.consentType) {
      case UserConsentType.c1:
        break;
      case UserConsentType.c2:
        _c2 = updated;
      case UserConsentType.c5:
        _c5 = updated;
    }
    return _consentsResponse();
  }
}
