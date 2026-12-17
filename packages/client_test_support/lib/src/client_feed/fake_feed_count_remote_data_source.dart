// The contract of the data source lives in the module's src/.
// ignore_for_file: implementation_imports

import 'package:client_feed/src/common/filters/data/datasources/feed_count_remote_data_source.dart';
import 'package:client_test_support/src/client_feed/fake_feed_remote_data_source.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';

/// `GET /v1/events/feed/count` (BRQ-03 S3 step 2): how many events match the
/// filters, over the events the fake feed server holds.
class FakeFeedCountRemoteDataSource implements FeedCountRemoteDataSource {
  FakeFeedCountRemoteDataSource(this._feed);

  final FakeFeedRemoteDataSource _feed;

  /// The operation a test holds, counts or fails with `FakeCallControl`.
  static const countOp = 'feed.count';

  /// Every count request, in order: the city the client named.
  final List<String?> cityRequests = [];

  @override
  Future<int> count({
    String? cityId,
    List<String>? categoryIds,
    String? dateFrom,
    String? dateTo,
    List<String>? languages,
    bool? hasFreeSeats,
  }) async {
    cityRequests.add(cityId);
    await FakeCallControl.instance.enter(countOp);
    return _feed
        .matching(
          cityId: cityId,
          categoryIds: categoryIds,
          dateFrom: dateFrom,
          dateTo: dateTo,
          languages: languages,
          hasFreeSeats: hasFreeSeats,
        )
        .length;
  }
}
