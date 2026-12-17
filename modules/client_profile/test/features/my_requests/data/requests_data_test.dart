import 'package:client_profile/src/features/my_requests/data/api/requests_api.dart';
import 'package:client_profile/src/features/my_requests/data/datasources/requests_remote_data_source.dart';
import 'package:client_profile/src/features/my_requests/data/repositories/requests_repository_impl.dart';
import 'package:client_profile/src/features/my_requests/domain/entities/request_group_filter.dart';
import 'package:client_profile/src/features/my_requests/domain/failures/request_not_found_failure.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRemote extends Mock implements RequestsRemoteDataSource {}

Map<String, Object?> _item(
  String id,
  String created, {
  String type = 'join_request',
  String status = 'under_review',
  String detail = 'pending',
  Map<String, Object?> subject = const {},
}) => {
  'request_id': id,
  'type': type,
  'status': status,
  'status_detail': detail,
  'subject': {
    'kind': 'event',
    'label': 'Hike',
    'event_id': null,
    'case_number': null,
    'target_type': null,
    'category': null,
    ...subject,
  },
  'created_at': created,
  'updated_at': created,
  'deadline_at': null,
};

DioException _backend(int status, String code) {
  final request = RequestOptions(path: '/v1/requests/x');
  return DioException(
    requestOptions: request,
    type: DioExceptionType.badResponse,
    response: Response<Map<String, dynamic>>(
      requestOptions: request,
      statusCode: status,
      data: <String, dynamic>{
        'message': 'x',
        'code': status,
        'details': <String, dynamic>{'status_code': status, 'error_code': code},
      },
    ),
  );
}

void main() {
  late _MockRemote remote;
  late RequestsRepositoryImpl repository;

  setUpAll(() => registerFallbackValue(RequestGroup.active));

  setUp(() {
    remote = _MockRemote();
    repository = RequestsRepositoryImpl(remote);
  });

  test('the summary is the number of active requests', () async {
    when(() => remote.summary()).thenAnswer(
      (_) async => RequestSummaryResponse.fromJson({'active_count': 3}),
    );

    expect((await repository.activeCount()).toOption().toNullable(), 3);
  });

  test('the list is newest first and asks for the chip', () async {
    when(() => remote.list(any())).thenAnswer(
      (_) async => RequestPageResponse.fromJson({
        'items': [
          _item('old', '2026-11-01T10:00:00Z'),
          _item('new', '2026-11-20T10:00:00Z'),
        ],
        'pagination': {
          'page': 1,
          'limit': 100,
          'total_items': 2,
          'total_pages': 1,
          'has_next': false,
          'has_previous': false,
        },
      }),
    );

    final items = (await repository.list(
      RequestGroupFilter.completed,
    )).toOption().toNullable();

    expect(items?.map((i) => i.id), ['new', 'old']);
    expect(items?.first.subjectLabel, 'Hike');
    verify(() => remote.list(RequestGroup.completed)).called(1);
  });

  test(
    'a report row keeps its target and category, other rows have none',
    () async {
      when(() => remote.list(any())).thenAnswer(
        (_) async => RequestPageResponse.fromJson({
          'items': [
            _item(
              'report',
              '2026-11-21T10:00:00Z',
              type: 'report',
              subject: {
                'kind': 'case',
                'label': 'KZ-2026-000123',
                'case_number': 'KZ-2026-000123',
                'target_type': 'message',
                'category': {'code': 'r11', 'label': 'Spam'},
              },
            ),
            _item('join', '2026-11-20T10:00:00Z'),
          ],
          'pagination': {
            'page': 1,
            'limit': 100,
            'total_items': 2,
            'total_pages': 1,
            'has_next': false,
            'has_previous': false,
          },
        }),
      );

      final items = (await repository.list(
        RequestGroupFilter.active,
      )).toOption().toNullable();

      expect(items?.first.targetType, 'message');
      expect(items?.first.categoryLabel, 'Spam');
      expect(items?.last.targetType, isNull);
      expect(items?.last.categoryLabel, isNull);
    },
  );

  test('a type and a state this client does not know pass through', () async {
    when(() => remote.list(any())).thenAnswer(
      (_) async => RequestPageResponse.fromJson({
        'items': [
          _item(
            'x',
            '2026-11-20T10:00:00Z',
            type: 'deletion_progress',
            detail: 'in_progress',
          ),
        ],
        'pagination': {
          'page': 1,
          'limit': 100,
          'total_items': 1,
          'total_pages': 1,
          'has_next': false,
          'has_previous': false,
        },
      }),
    );

    final item = (await repository.list(
      RequestGroupFilter.active,
    )).toOption().toNullable()?.single;

    expect(item?.type, 'deletion_progress');
    expect(item?.statusDetail, 'in_progress');
  });

  test('the detail maps the timeline, reason, refs and actions', () async {
    when(() => remote.detail(any())).thenAnswer(
      (_) async => RequestDetailResponse.fromJson({
        ..._item(
          'r-1',
          '2026-11-20T10:00:00Z',
          type: 'export',
          detail: 'ready',
        ),
        'timeline': [
          {
            'status_detail': 'ready',
            'occurred_at': '2026-11-21T10:00:00Z',
            'note': null,
          },
          {
            'status_detail': 'preparing',
            'occurred_at': '2026-11-20T10:00:00Z',
            'note': null,
          },
        ],
        'reason': 'Because',
        'reply_outcome': 'action_taken',
        'actions': [
          {
            'kind': 'download_export',
            'available_until': '2026-11-28T10:00:00Z',
          },
          {'kind': 'something_new', 'available_until': null},
        ],
        'refs': {
          'event_id': null,
          'participation_id': null,
          'export_id': 'e-1',
          'case_id': null,
          'decision_id': null,
        },
      }),
    );

    final detail = (await repository.detail('r-1')).toOption().toNullable();

    expect(detail?.timeline.map((e) => e.statusDetail), ['preparing', 'ready']);
    expect(detail?.reason, 'Because');
    expect(detail?.replyOutcome, 'action_taken');
    expect(detail?.refs.exportId, 'e-1');
    expect(detail?.actions.first.known?.name, 'downloadExport');
    expect(detail?.actions.last.known, isNull);
  });

  test('a request that no longer exists is its own failure', () async {
    when(() => remote.detail(any()))
        .thenThrow(_backend(404, 'REQUEST_NOT_FOUND'));

    final failure = (await repository.detail('gone'))
        .swap()
        .toOption()
        .toNullable();

    expect(failure, isA<RequestNotFoundFailure>());
  });

  test('a malformed answer is a failure', () async {
    when(() => remote.summary()).thenAnswer(
      (_) async => RequestSummaryResponse.fromJson(<String, Object?>{}),
    );

    expect((await repository.activeCount()).isLeft(), isTrue);
  });
}
