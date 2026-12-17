import 'package:flutter/foundation.dart';

/// One earlier page of a `Shared/Breadcrumbs` path, shown as a link.
@immutable
class DsBreadcrumb {
  const DsBreadcrumb({required this.label, required this.onPressed})
    : assert(label != '', 'A breadcrumb needs a label');

  /// Name of the page.
  final String label;

  /// Opens the page; null disables the link.
  final VoidCallback? onPressed;
}
