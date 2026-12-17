import 'package:client_profile/src/features/my_requests/domain/entities/request_detail.dart';
import 'package:client_profile/src/features/my_requests/domain/entities/request_group_filter.dart';
import 'package:client_profile/src/features/my_requests/domain/entities/request_item.dart';
import 'package:core/core.dart';

/// The requests of the signed-in user (`requests_get_summary`,
/// `requests_list_requests`, `requests_get_request`).
abstract interface class RequestsRepository {
  /// The number of active (under review) requests (S8 step 1).
  FutureEither<int> activeCount();

  /// The requests of [group], newest first. Completed ones older than 12
  /// months are not returned (R13).
  FutureEither<List<RequestItem>> list(RequestGroupFilter group);

  FutureEither<RequestDetail> detail(String requestId);
}
