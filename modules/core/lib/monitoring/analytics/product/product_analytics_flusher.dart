import 'dart:async';

import 'package:core/monitoring/analytics/product/product_analytics_provider.dart';
import 'package:flutter/widgets.dart';

/// Sends the counted events when the app goes to the background (BRQ-14 S4,
/// contract A9). Register with `WidgetsBinding.instance.addObserver`.
final class ProductAnalyticsFlusher with WidgetsBindingObserver {
  ProductAnalyticsFlusher(this._provider);

  final ProductAnalyticsProvider _provider;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      unawaited(_provider.flush());
    }
  }
}
