import 'package:design_system_widgetbook/src/product/common/product_filters_pickers.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Product / Mobile / Places`: `Product/Mobile/LocationPicker` of page
/// `06 — Product · Mobile`, one use case per target and status; the picker
/// itself is built by [ProductFiltersPickers.locationPicker].
abstract final class MobilePlacesFolder {
  static const String name = 'Places';

  /// Families in catalogue order.
  static const List<String> families = ['MobileLocationPicker'];

  static List<WidgetbookComponent> components() => [
    ProductFiltersPickers.locationPicker(desktop: false),
  ];

  static WidgetbookFolder folder() =>
      WidgetbookFolder(name: name, children: components());
}
