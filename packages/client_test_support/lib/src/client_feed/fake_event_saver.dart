import 'package:client_test_support/src/client_feed/fake_feed_remote_data_source.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shared/shared.dart';

/// The Save of a feed card at the contract `shared` gives the feed
/// (`EventSaver`; the events module implements it over `POST` and `DELETE`
/// `/v1/events/{id}/save`): only a signed-in viewer saves (a guest's `401`);
/// the state is kept on the events of [FakeFeedRemoteDataSource], so a
/// reloaded feed shows it.
class FakeEventSaver implements EventSaver {
  FakeEventSaver(this._session, this._feed);

  final ClientViewerSession _session;
  final FakeFeedRemoteDataSource _feed;

  /// The operation a test holds, counts or fails with `FakeCallControl`.
  static const saveOp = 'feed.save';

  /// The event ids of every save request, in order, with the wanted state.
  final List<({String eventId, bool saved})> requests = [];

  @override
  FutureEither<bool> setSaved(String eventId, {required bool saved}) async {
    requests.add((eventId: eventId, saved: saved));
    try {
      await FakeCallControl.instance.enter(saveOp);
    } on DioException catch (error) {
      return Left(await error.toFailure(source: '$runtimeType.setSaved'));
    }
    if (!_session.viewer.isSignedIn) {
      return const Left(UnauthorizedFailure(source: 'FakeEventSaver'));
    }
    _feed.setSaved(eventId, saved: saved);
    return Right(saved);
  }
}
