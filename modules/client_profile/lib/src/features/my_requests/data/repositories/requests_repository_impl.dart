import 'package:client_profile/src/features/my_requests/data/api/requests_api.dart'
    as api;
import 'package:client_profile/src/features/my_requests/data/datasources/requests_remote_data_source.dart';
import 'package:client_profile/src/features/my_requests/domain/entities/request_action_refs.dart';
import 'package:client_profile/src/features/my_requests/domain/entities/request_detail.dart';
import 'package:client_profile/src/features/my_requests/domain/entities/request_group_filter.dart';
import 'package:client_profile/src/features/my_requests/domain/entities/request_item.dart';
import 'package:client_profile/src/features/my_requests/domain/failures/request_not_found_failure.dart';
import 'package:client_profile/src/features/my_requests/domain/repositories/requests_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: RequestsRepository)
class RequestsRepositoryImpl implements RequestsRepository {
  RequestsRepositoryImpl(this._remote);

  final RequestsRemoteDataSource _remote;

  @override
  FutureEither<int> activeCount() => _run(
    'summary',
    () async => (await _remote.summary()).activeCount,
  );

  @override
  FutureEither<List<RequestItem>> list(RequestGroupFilter group) =>
      _run('list', () async {
        final page = await _remote.list(switch (group) {
          RequestGroupFilter.active => api.RequestGroup.active,
          RequestGroupFilter.completed => api.RequestGroup.completed,
        });
        // Newest first, whatever the order the server answered in.
        return [
          for (final item in page.items)
            RequestItem(
              id: item.requestId,
              type: item.type.value,
              status: item.status.value,
              statusDetail: item.statusDetail.value,
              subjectLabel: item.subject.label,
              createdAt: item.createdAt,
              updatedAt: item.updatedAt,
              deadlineAt: item.deadlineAt,
              targetType: item.subject.targetType?.value,
              categoryLabel: item.subject.category?.label,
            ),
        ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      });

  @override
  FutureEither<RequestDetail> detail(String requestId) =>
      _run('detail', () async {
        final response = await _remote.detail(requestId);
        return RequestDetail(
          id: response.requestId,
          type: response.type.value,
          status: response.status.value,
          statusDetail: response.statusDetail.value,
          subjectLabel: response.subject.label,
          createdAt: response.createdAt,
          updatedAt: response.updatedAt,
          deadlineAt: response.deadlineAt,
          targetType: response.subject.targetType?.value,
          categoryLabel: response.subject.category?.label,
          reason: response.reason,
          replyOutcome: response.replyOutcome,
          timeline: [
            for (final entry in response.timeline)
              RequestTimelineEntry(
                statusDetail: entry.statusDetail.value,
                occurredAt: entry.occurredAt,
                note: entry.note,
              ),
          ]..sort((a, b) => a.occurredAt.compareTo(b.occurredAt)),
          actions: [
            for (final action in response.actions)
              RequestActionOffer(
                kind: action.kind,
                availableUntil: action.availableUntil,
              ),
          ],
          refs: RequestActionRefs(
            eventId: response.refs.eventId,
            participationId: response.refs.participationId,
            exportId: response.refs.exportId,
            caseId: response.refs.caseId,
            decisionId: response.refs.decisionId,
          ),
        );
      });

  FutureEither<T> _run<T>(String operation, Future<T> Function() body) async {
    try {
      return Right(await body());
    } on Object catch (error) {
      if (error is Exception) {
        final failure = await error.toFailure(
          source: '$runtimeType.$operation',
        );
        // By `details.error_code`, never by message text.
        if (failure is BackendFailure &&
            failure.details?.errorCode == 'REQUEST_NOT_FOUND') {
          return Left(
            RequestNotFoundFailure(
              source: failure.source,
              details: failure.details,
            ),
          );
        }
        return Left(failure);
      }
      // A response that does not match the contract (generated decoders
      // throw errors, not exceptions).
      return Left(InvalidResponseFailure(source: '$runtimeType.$operation'));
    }
  }
}
