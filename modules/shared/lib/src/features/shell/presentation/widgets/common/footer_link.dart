import 'package:flutter/foundation.dart';

/// One link of `Product/Desktop/Footer` or `Product/Mobile/Footer`: the
/// legal documents (BRQ-14 S2), the community rules, support, about.
@immutable
class FooterLink {
  const FooterLink({required this.label, required this.onPressed})
    : assert(label != '', 'A footer link needs a label');

  /// Link text, for example «Политика конфиденциальности».
  final String label;

  /// Opens the page; null shows the link disabled.
  final VoidCallback? onPressed;
}
