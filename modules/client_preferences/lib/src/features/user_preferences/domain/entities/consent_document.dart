import 'package:equatable/equatable.dart';

/// A legal document version a consent was given for (BRQ-02 R6).
class ConsentDocument extends Equatable {
  const ConsentDocument({required this.type, required this.version});

  /// The contract's `document_type`, for example `marketing`.
  final String type;

  /// For example `1.0`.
  final String version;

  @override
  List<Object?> get props => [type, version];
}
