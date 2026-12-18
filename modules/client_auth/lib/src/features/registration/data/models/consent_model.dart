import 'package:equatable/equatable.dart';

/// A consent the registration asks for.
class ConsentModel extends Equatable {
  const ConsentModel({
    required this.id,
    required this.version,
    required this.title,
    required this.isRequired,
  });

  /// Stable name of the consent; also names the document it refers to.
  final String id;

  /// The version of the document the person agrees to, for example `1.0`.
  final String version;

  /// Already localized for the requested language.
  final String title;

  /// Whether an account cannot be created without it.
  final bool isRequired;

  @override
  List<Object?> get props => [id, version, title, isRequired];
}
