import 'package:equatable/equatable.dart';

/// Where a person can reach the people who run the app: an email address, a
/// web address or a phone number, as configured for the app.
class SupportContact extends Equatable {
  const SupportContact._({required this.label, required this.uri});

  /// The contact as configured, with surrounding spaces removed.
  final String label;

  /// What opens it: the address itself when it has a scheme, `mailto:` for an
  /// address with an at sign, otherwise `tel:`.
  final Uri uri;

  /// The contact for the configured [value]; null when it is empty or cannot
  /// be read as an address.
  static SupportContact? tryParse(String? value) {
    final label = value?.trim() ?? '';
    final address = Uri.tryParse(label);
    if (label.isEmpty || address == null) return null;
    final uri = address.hasScheme
        ? address
        : label.contains('@')
        ? Uri(scheme: 'mailto', path: label)
        : Uri(scheme: 'tel', path: label.replaceAll(' ', ''));
    return SupportContact._(label: label, uri: uri);
  }

  @override
  List<Object?> get props => [label, uri];
}
