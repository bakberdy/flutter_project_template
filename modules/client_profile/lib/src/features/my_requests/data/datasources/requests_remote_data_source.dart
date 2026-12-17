import 'package:client_profile/src/features/my_requests/data/api/requests_api.dart';
import 'package:injectable/injectable.dart';

/// The requests operations of the generated `/v1` client.
abstract interface class RequestsRemoteDataSource {
  Future<RequestSummaryResponse> summary();

  Future<RequestPageResponse> list(RequestGroup group);

  Future<RequestDetailResponse> detail(String requestId);
}

@Singleton(as: RequestsRemoteDataSource)
class RequestsRemoteDataSourceImpl implements RequestsRemoteDataSource {
  RequestsRemoteDataSourceImpl(this._api);

  /// One page of this size holds the requests of a person (the list shows
  /// the newest first and drops completed ones after 12 months, R13).
  static const pageSize = 100;

  final RequestsApi _api;

  @override
  Future<RequestSummaryResponse> summary() =>
      _api.requests.requestsGetSummary();

  @override
  Future<RequestPageResponse> list(RequestGroup group) => _api.requests
      .requestsListRequests(pageNumber: 1, limit: pageSize, group: group);

  @override
  Future<RequestDetailResponse> detail(String requestId) =>
      _api.requests.requestsGetRequest(requestId: requestId);
}
