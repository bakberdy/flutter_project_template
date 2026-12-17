// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_auth/src/features/risk_acknowledgment/data/api/risk_acknowledgment_api.dart';
import 'package:client_auth/src/features/risk_acknowledgment/data/datasources/risk_acknowledgment_remote_data_source.dart';
import 'package:client_test_support/src/testing/client_api_error.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';

/// The risk-acknowledgment state of the viewer (`GET /v1/users/me`, the
/// `risk_acknowledgments` part) and its acceptance (BRQ-01 / story 104.1).
///
/// The state follows `ClientViewer.participantRiskAcknowledged` and
/// `organizerRiskAcknowledged`; accepting one flips it on the session's
/// viewer, so the next read says "current". When it is not current, the
/// documents [requiredDocuments] are required.
class FakeRiskAcknowledgmentRemoteDataSource
    implements RiskAcknowledgmentRemoteDataSource {
  FakeRiskAcknowledgmentRemoteDataSource(this._session);

  final ClientViewerSession _session;

  /// The operations a test holds, counts or fails with `FakeCallControl`.
  static const getStateOp = 'risk_acknowledgment.get_state';
  static const acceptOp = 'risk_acknowledgment.accept';

  /// The documents a viewer who has not acknowledged must accept.
  List<({String type, String version})> requiredDocuments = const [
    (type: 'terms_of_service', version: '1.0'),
    (type: 'community_rules', version: '1.0'),
  ];

  /// The acceptances the server stored, oldest first (what the screen sent:
  /// the kind and the document versions).
  final List<UserAcknowledgmentRequest> acceptedRequests = [];

  UserAcknowledgmentState _state({required bool acknowledged}) =>
      UserAcknowledgmentState(
        isCurrent: acknowledged,
        requiredDocuments: acknowledged
            ? const []
            : [
                for (final document in requiredDocuments)
                  UserDocumentVersion(
                    documentType: document.type,
                    version: document.version,
                  ),
              ],
      );

  @override
  Future<UserAccountResponse> getCurrentUser() async {
    await FakeCallControl.instance.enter(getStateOp);
    final viewer = _session.viewer;
    if (!viewer.isSignedIn) {
      throw fakeClientApiError(
        path: '/v1/users/me',
        statusCode: 401,
        errorCode: 'UNAUTHORIZED',
      );
    }
    return UserAccountResponse(
      riskAcknowledgments: UserRiskAcknowledgments(
        participant: _state(acknowledged: viewer.participantRiskAcknowledged),
        organizer: _state(acknowledged: viewer.organizerRiskAcknowledged),
      ),
    );
  }

  @override
  Future<UserAcknowledgmentResponse> accept(
    UserAcknowledgmentRequest body,
  ) async {
    await FakeCallControl.instance.enter(acceptOp);
    final viewer = _session.viewer;
    if (!viewer.isSignedIn) {
      throw fakeClientApiError(
        path: '/v1/users/me/risk-acknowledgments',
        statusCode: 401,
        errorCode: 'UNAUTHORIZED',
        method: 'POST',
      );
    }
    acceptedRequests.add(body);
    _session.viewer = body.type == UserAcknowledgmentType.participant
        ? viewer.copyWith(participantRiskAcknowledged: true)
        : viewer.copyWith(organizerRiskAcknowledged: true);
    return UserAcknowledgmentResponse(
      type: body.type,
      acceptedAt: _session.now(),
      documents: body.documents,
    );
  }
}
