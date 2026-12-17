import 'package:core/monitoring/analytics/analytics_events.dart';

/// The client taxonomy of the anonymous product counters
/// (`AnalyticsEventName` of the contract, BRQ-14 S4 step 1). `attend` is
/// counted by the server only and is not part of it.
enum ProductAnalyticsName {
  screenView('screen_view'),
  eventView('event_view'),
  join('join'),
  confirm('confirm'),
  create('create'),
  publish('publish'),
  report('report'),
  shareOpened('share_opened');

  const ProductAnalyticsName(this.wire);

  /// The value sent to `analytics_ingest_events`.
  final String wire;
}

/// One anonymous occurrence. Only non-identifying parameters exist: the
/// screen route name (never with ids), the category catalog id and the event
/// type (BRQ-14 R10, AC10).
final class ProductAnalyticsEvent extends AnalyticsEvent {
  ProductAnalyticsEvent(
    this.kind, {
    this.screen,
    this.categoryId,
    this.eventType,
  }) : super(name: kind.wire);

  /// A view of a screen from a fixed client list, for example `feed`.
  factory ProductAnalyticsEvent.screenView(String screen) =>
      ProductAnalyticsEvent(ProductAnalyticsName.screenView, screen: screen);

  final ProductAnalyticsName kind;
  final String? screen;
  final String? categoryId;
  final String? eventType;
}
