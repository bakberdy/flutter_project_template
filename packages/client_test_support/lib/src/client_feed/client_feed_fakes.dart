// The contracts live in the modules' src/.
// ignore_for_file: implementation_imports

import 'package:client_feed/src/common/feed_mode/data/datasources/feed_mode_remote_data_source.dart';
import 'package:client_feed/src/common/filters/data/datasources/feed_count_remote_data_source.dart';
import 'package:client_feed/src/common/location/data/datasources/districts_remote_data_source.dart';
import 'package:client_feed/src/common/location/data/services/location_platform.dart';
import 'package:client_feed/src/common/popular_places/data/datasources/popular_places_remote_data_source.dart';
import 'package:client_feed/src/features/feed/data/datasources/feed_remote_data_source.dart';
import 'package:client_test_support/src/client_feed/fake_districts_remote_data_source.dart';
import 'package:client_test_support/src/client_feed/fake_event_saver.dart';
import 'package:client_test_support/src/client_feed/fake_feed_count_remote_data_source.dart';
import 'package:client_test_support/src/client_feed/fake_feed_mode_remote_data_source.dart';
import 'package:client_test_support/src/client_feed/fake_feed_remote_data_source.dart';
import 'package:client_test_support/src/client_feed/fake_location_platform.dart';
import 'package:client_test_support/src/client_feed/fake_popular_places_remote_data_source.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/fake_aware_get_it_helper.dart';
import 'package:get_it/get_it.dart';
import 'package:shared/shared.dart';

export 'package:client_test_support/src/client_feed/fake_districts_remote_data_source.dart';
export 'package:client_test_support/src/client_feed/fake_event_saver.dart';
export 'package:client_test_support/src/client_feed/fake_feed_count_remote_data_source.dart';
export 'package:client_test_support/src/client_feed/fake_feed_event.dart';
export 'package:client_test_support/src/client_feed/fake_feed_mode_remote_data_source.dart';
export 'package:client_test_support/src/client_feed/fake_feed_remote_data_source.dart';
export 'package:client_test_support/src/client_feed/fake_location_platform.dart';
export 'package:client_test_support/src/client_feed/fake_popular_places_remote_data_source.dart';

/// Registers the fakes of the `client_feed` data sources: the feed and the
/// search, the non-personalized mode, the filter count, the districts, the
/// popular places, the device location plugins (at the module's
/// `LocationPlatform`) and the Save of a feed card (at `EventSaver` of
/// `shared`, which the events module implements).
///
/// Called by `ClientFakeEnvironment.create` BEFORE the modules start, so
/// each fake is registered as the implementation of its contract: the
/// module then skips its real registration and the real repositories are
/// built on the fake. A test seeds through `sl<FakeFeedRemoteDataSource>()`
/// and the other fakes registered under their own type.
///
/// Owned by the client_feed worker: edit only `lib/src/client_feed/**`.
Future<void> registerClientFeedFakes(GetIt sl) async {
  final session = sl<ClientViewerSession>();
  final modes = FakeFeedModeRemoteDataSource(session);
  final feed = FakeFeedRemoteDataSource(session, modes);
  final count = FakeFeedCountRemoteDataSource(feed);
  final districts = FakeDistrictsRemoteDataSource();
  final places = FakePopularPlacesRemoteDataSource();
  final platform = FakeLocationPlatform();
  final saver = FakeEventSaver(session, feed);
  sl
    ..registerSingleton<FakeFeedModeRemoteDataSource>(modes)
    ..registerSingleton<FakeFeedRemoteDataSource>(feed)
    ..registerSingleton<FakeFeedCountRemoteDataSource>(count)
    ..registerSingleton<FakeDistrictsRemoteDataSource>(districts)
    ..registerSingleton<FakePopularPlacesRemoteDataSource>(places)
    ..registerSingleton<FakeLocationPlatform>(platform)
    ..registerSingleton<FakeEventSaver>(saver);
  await registerFake<FeedModeRemoteDataSource>(sl, modes);
  await registerFake<FeedRemoteDataSource>(sl, feed);
  await registerFake<FeedCountRemoteDataSource>(sl, count);
  await registerFake<DistrictsRemoteDataSource>(sl, districts);
  await registerFake<PopularPlacesRemoteDataSource>(sl, places);
  await registerFake<LocationPlatform>(sl, platform);
  await registerFake<EventSaver>(sl, saver);
}
