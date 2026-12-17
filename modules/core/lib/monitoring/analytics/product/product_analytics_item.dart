import 'package:core/monitoring/analytics/product/product_analytics_event.dart';

/// Occurrences of one event in one UTC hour with the same parameters,
/// aggregated on the device (`AnalyticsEventItem`).
final class ProductAnalyticsItem {
  ProductAnalyticsItem({
    required this.name,
    required this.hour,
    required this.screen,
    required this.categoryId,
    required this.eventType,
    this.count = 1,
  });

  /// Counts [event] in the hour of [at].
  factory ProductAnalyticsItem.of(ProductAnalyticsEvent event, DateTime at) {
    final utc = at.toUtc();
    return ProductAnalyticsItem(
      name: event.kind,
      hour: DateTime.utc(utc.year, utc.month, utc.day, utc.hour),
      screen: event.screen,
      categoryId: event.categoryId,
      eventType: event.eventType,
    );
  }

  /// The contract allows 1–100 per item.
  static const maxCount = 100;

  final ProductAnalyticsName name;
  final DateTime hour;
  final String? screen;
  final String? categoryId;
  final String? eventType;
  int count;

  /// Items with the same key are merged into one.
  String get key =>
      '${name.wire}|${hour.toIso8601String()}|$screen|'
      '$categoryId|$eventType';

  Map<String, Object?> toJson() => {
    'name': name.wire,
    'hour': hour.toIso8601String(),
    'screen': screen,
    'category_id': categoryId,
    'event_type': eventType,
    'count': count,
  };
}
