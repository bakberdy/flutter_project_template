import 'package:equatable/equatable.dart';

/// A consent the registration asks for, with the version of its document
/// the person is shown; a granted consent carries that exact version.
class ConsentDocument extends Equatable {
  const ConsentDocument({
    required this.id,
    required this.title,
    required this.version,
    required this.isRequired,
  });

  /// Stable name; also names the document a link opens.
  final String id;

  /// Localized for the interface language.
  final String title;

  /// For example `1.0`.
  final String version;

  /// Whether an account cannot be created without it.
  final bool isRequired;

  @override
  List<Object?> get props => [id, title, version, isRequired];
}
