import 'package:equatable/equatable.dart';

/// One document version a risk acknowledgment links to (BRQ-01 S6.1, S6.2).
class AcknowledgmentDocument extends Equatable {
  const AcknowledgmentDocument({required this.type, required this.version});

  /// The wire value of the contract's `LegalDocumentType`, for example
  /// `terms_of_service`; an unknown value is kept as it is.
  final String type;
  final String version;

  @override
  List<Object?> get props => [type, version];
}
