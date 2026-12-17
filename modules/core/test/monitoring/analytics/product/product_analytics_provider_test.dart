import 'dart:convert';

import 'package:core/core.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

final class _RecordingSender implements ProductAnalyticsSender {
  final List<List<ProductAnalyticsItem>> batches = [];
  bool fail = false;

  @override
  Future<void> send(List<ProductAnalyticsItem> items) async {
    if (fail) throw StateError('network');
    batches.add(items);
  }
}

void main() {
  late _RecordingSender sender;
  late ProductAnalyticsProvider provider;
  var now = DateTime.utc(2026, 12, 1, 10, 25, 30);

  setUp(() {
    now = DateTime.utc(2026, 12, 1, 10, 25, 30);
    sender = _RecordingSender();
    provider = ProductAnalyticsProvider(
      sender,
      flushInterval: const Duration(hours: 1),
      now: () => now,
    );
  });

  tearDown(() => provider.dispose());

  test('aggregates the same event in the same hour into one item', () async {
    await provider.track(ProductAnalyticsEvent.screenView('feed'));
    await provider.track(ProductAnalyticsEvent.screenView('feed'));
    await provider.track(ProductAnalyticsEvent.screenView('event_detail'));
    await provider.flush();

    expect(sender.batches, hasLength(1));
    final items = sender.batches.single;
    expect(items, hasLength(2));
    final feed = items.firstWhere((item) => item.screen == 'feed');
    expect(feed.count, 2);
    expect(feed.hour, DateTime.utc(2026, 12, 1, 10));
  });

  test('a new hour starts a new item', () async {
    await provider.track(ProductAnalyticsEvent.screenView('feed'));
    now = DateTime.utc(2026, 12, 1, 11, 1);
    await provider.track(ProductAnalyticsEvent.screenView('feed'));
    await provider.flush();

    expect(sender.batches.single, hasLength(2));
  });

  test('caps an item at 100 occurrences', () async {
    for (var i = 0; i < 130; i++) {
      await provider.track(ProductAnalyticsEvent.screenView('feed'));
    }
    await provider.flush();

    expect(sender.batches.single.single.count, 100);
  });

  test('a failed batch is dropped and never retried', () async {
    sender.fail = true;
    await provider.track(ProductAnalyticsEvent.screenView('feed'));
    await provider.flush();
    sender.fail = false;
    await provider.flush();

    expect(sender.batches, isEmpty);
  });

  test('ignores other events, user ids and user properties', () async {
    await provider.track(
      const AnalyticsEvent(
        name: AnalyticsEventNames.loginCompleted,
        properties: {AnalyticsPropertyKeys.userId: 'u-1'},
      ),
    );
    await provider.setUserId('u-1');
    await provider.setUserProperty({'phone': '+77000000000'});
    await provider.flush();

    expect(sender.batches, isEmpty);
  });

  test('the payload carries no identifiers', () {
    final item = ProductAnalyticsItem.of(
      ProductAnalyticsEvent(
        ProductAnalyticsName.eventView,
        categoryId: '3f2c0a7e-0000-4000-8000-000000000001',
        eventType: 'open',
      ),
      now,
    );

    expect(item.toJson().keys, {
      'name',
      'hour',
      'screen',
      'category_id',
      'event_type',
      'count',
    });
    expect(item.toJson()['name'], 'event_view');
  });

  test('never sends more than 100 items per batch', () async {
    for (var i = 0; i < 120; i++) {
      await provider.track(ProductAnalyticsEvent.screenView('screen_$i'));
    }
    await provider.flush();

    expect(sender.batches.single, hasLength(100));
  });

  test('the Dio sender sends no authorization or instance header', () async {
    late RequestOptions captured;
    final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
      ..httpClientAdapter = _CaptureAdapter((options) => captured = options);
    final sender = DioProductAnalyticsSender(
      baseUrl: 'https://api.test',
      dio: dio,
    );

    await sender.send([
      ProductAnalyticsItem.of(ProductAnalyticsEvent.screenView('feed'), now),
    ]);

    expect(captured.path, '/v1/analytics/events');
    final names = captured.headers.keys.map((key) => key.toLowerCase());
    expect(names, isNot(contains('authorization')));
    expect(names, isNot(contains('x-client-instance')));
    expect(jsonEncode(captured.data), isNot(contains('user')));
  });
}

final class _CaptureAdapter implements HttpClientAdapter {
  _CaptureAdapter(this.onFetch);

  final void Function(RequestOptions) onFetch;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    onFetch(options);
    return ResponseBody.fromString('', 204);
  }

  @override
  void close({bool force = false}) {}
}
