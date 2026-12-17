import 'dart:async';

import 'package:core/monitoring/analytics/analytics.dart';
import 'package:core/monitoring/analytics/analytics_events.dart';
import 'package:core/monitoring/analytics/product/product_analytics_event.dart';
import 'package:core/monitoring/analytics/product/product_analytics_item.dart';
import 'package:core/monitoring/analytics/product/product_analytics_sender.dart';

/// Anonymous daily counters on the app's own backend (Story 103.10, BRQ-14 S4).
///
/// Counts [ProductAnalyticsEvent]s per hour and parameters, and sends at most
/// one batch per [flushInterval] or on [flush] (the app going to the
/// background). A failed batch is dropped, never queued or retried (contract
/// A9). It never blocks the UI. Any other [AnalyticsEvent], and any user id or
/// user property, is ignored: nothing here can identify a person or a device.
final class ProductAnalyticsProvider implements AnalyticsProvider {
  ProductAnalyticsProvider(
    this._sender, {
    this.flushInterval = const Duration(minutes: 1),
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  /// The contract takes 1–100 items per batch.
  static const maxItemsPerBatch = 100;

  final ProductAnalyticsSender _sender;
  final Duration flushInterval;
  final DateTime Function() _now;
  final Map<String, ProductAnalyticsItem> _pending = {};
  Timer? _timer;
  bool _sending = false;

  @override
  Future<void> track(AnalyticsEvent event) async {
    if (event is! ProductAnalyticsEvent) return;
    final item = ProductAnalyticsItem.of(event, _now());
    final existing = _pending[item.key];
    if (existing != null && existing.count < ProductAnalyticsItem.maxCount) {
      existing.count++;
    } else if (existing == null) {
      _pending[item.key] = item;
    }
    _timer ??= Timer(flushInterval, () => unawaited(flush()));
  }

  /// Sends what is counted so far. Never throws.
  Future<void> flush() async {
    _timer?.cancel();
    _timer = null;
    if (_sending || _pending.isEmpty) return;
    _sending = true;
    final items = _pending.values.take(maxItemsPerBatch).toList();
    for (final item in items) {
      _pending.remove(item.key);
    }
    try {
      await _sender.send(items);
    } on Object {
      // Dropped on any failure (A9); analytics never surfaces an error.
    } finally {
      _sending = false;
      if (_pending.isNotEmpty) {
        _timer ??= Timer(flushInterval, () => unawaited(flush()));
      }
    }
  }

  @override
  Future<void> setUserId(String? userId) async {}

  @override
  Future<void> setUserProperty(Map<String, dynamic> properties) async {}

  void dispose() => _timer?.cancel();
}
