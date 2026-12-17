import 'package:design_system_widgetbook/src/product/common/product_filters_pickers.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Product / Desktop / Places`: `Product/Desktop/LocationPicker` of page
/// `05 — Product · Desktop`, one use case per target and status; the picker
/// itself is built by [ProductFiltersPickers.locationPicker].
abstract final class DesktopPlacesFolder {
  static const String name = 'Places';

  /// Families in catalogue order.
  static const List<String> families = ['DesktopLocationPicker'];

  static List<WidgetbookComponent> components() => [
    ProductFiltersPickers.locationPicker(desktop: true),
  ];

  static WidgetbookFolder folder() =>
      WidgetbookFolder(name: name, children: components());
}
