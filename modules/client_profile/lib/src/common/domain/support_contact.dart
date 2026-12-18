import 'package:core/core.dart';
import 'package:equatable/equatable.dart';

/// Where a person can reach the people who run the app: an email address, a
/// web address or a phone number, as configured for the app.
class SupportContact extends Equatable {
  const SupportContact._({required this.label, required this.uri});

  /// The contact as configured, with surrounding spaces removed.
  final String label;

  /// What opens it: `mailto:` for an address with an at sign, the address
  /// itself when it starts with `http`, otherwise `tel:`.
  final Uri uri;

  /// The contact for the configured [value]; null when it is empty.
  static SupportContact? tryParse(String? value) {
    final label = value?.trim() ?? '';
    if (label.isEmpty) return null;
    final uri = label.startsWith('http')
        ? Uri.tryParse(label)
        : label.contains('@')
        ? Uri(scheme: 'mailto', path: label)
        : Uri(scheme: 'tel', path: label.replaceAll(' ', ''));
    return uri == null ? null : SupportContact._(label: label, uri: uri);
  }

  @override
  List<Object?> get props => [label, uri];
}

/// The support contact the app was configured with.
abstract interface class SupportContactSource {
  /// The configured value; null or empty when the app has none.
  FutureEither<String?> read();
}
