import 'package:client_auth/src/features/risk_acknowledgment/data/api/risk_acknowledgment_api.dart'
    as api;
import 'package:client_auth/src/features/risk_acknowledgment/data/datasources/risk_acknowledgment_remote_data_source.dart';
import 'package:client_auth/src/features/risk_acknowledgment/data/repositories/risk_acknowledgment_repository_impl.dart';
import 'package:core/core.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../support.dart';

class _MockRemote extends Mock implements RiskAcknowledgmentRemoteDataSource {}

api.UserAccountResponse _account({
  required bool participantCurrent,
  bool organizerCurrent = true,
}) => api.UserAccountResponse.fromJson({
  'risk_acknowledgments': {
    'participant': {
      'is_current': participantCurrent,
      'required_documents': [
        {'document_type': 'terms_of_service', 'version': '1.0'},
        {'document_type': 'community_rules', 'version': '1.0'},
      ],
    },
    'organizer': {
      'is_current': organizerCurrent,
      'required_documents': <Object>[],
    },
  },
  'something_else': 1,
});

void main() {
  late _MockRemote remote;
  late RiskAcknowledgmentRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(
      const api.UserAcknowledgmentRequest(
        type: api.UserAcknowledgmentType.participant,
        accepted: true,
        documents: [],
      ),
    );
  });

  setUp(() {
    remote = _MockRemote();
    repository = RiskAcknowledgmentRepositoryImpl(remote);
  });

  test('reads the participant state and its documents', () async {
    when(
      () => remote.getCurrentUser(),
    ).thenAnswer((_) async => _account(participantCurrent: false));

    final result = await repository.getState(AcknowledgmentKind.participant);

    expect(result.getOrElse(() => currentState), staleState);
  });

  test('reads the organizer state', () async {
    when(
      () => remote.getCurrentUser(),
    ).thenAnswer((_) async => _account(participantCurrent: false));

    final result = await repository.getState(AcknowledgmentKind.organizer);

    expect(result.getOrElse(() => staleState).isCurrent, isTrue);
  });

  test('a malformed answer is an invalid-response failure', () async {
    when(() => remote.getCurrentUser()).thenThrow(const FormatException());

    final result = await repository.getState(AcknowledgmentKind.participant);

    expect(result.fold((f) => f, (_) => null), isA<InvalidResponseFailure>());
  });

  test('accept sends the type, the box and the versions', () async {
    when(() => remote.accept(any())).thenAnswer(
      (_) async => api.UserAcknowledgmentResponse.fromJson({
        'type': 'participant',
        'accepted_at': '2026-12-01T10:00:00Z',
        'documents': <Object>[],
      }),
    );

    final result = await repository.accept(AcknowledgmentKind.participant, [
      termsV1,
      rulesV1,
    ]);

    expect(result.isRight(), isTrue);
    final body =
        verify(() => remote.accept(captureAny())).captured.single
            as api.UserAcknowledgmentRequest;
    expect(body.type, api.UserAcknowledgmentType.participant);
    expect(body.accepted, isTrue);
    expect(body.documents.map((d) => d.documentType), [
      'terms_of_service',
      'community_rules',
    ]);
  });

  test('a stale version comes back as the backend failure (A22)', () async {
    final request = RequestOptions(path: '/v1/users/me/acknowledgments');
    when(() => remote.accept(any())).thenThrow(
      DioException(
        requestOptions: request,
        type: DioExceptionType.badResponse,
        response: Response<Map<String, dynamic>>(
          requestOptions: request,
          statusCode: 409,
          data: <String, dynamic>{
            'message': 'x',
            'code': 409,
            'details': <String, dynamic>{
              'status_code': 409,
              'error_code': 'DOCUMENT_VERSION_NOT_CURRENT',
            },
          },
        ),
      ),
    );

    final result = await repository.accept(AcknowledgmentKind.participant, [
      termsV1,
    ]);

    expect(
      result.fold((f) => f.details?.errorCode, (_) => null),
      'DOCUMENT_VERSION_NOT_CURRENT',
    );
  });
}
