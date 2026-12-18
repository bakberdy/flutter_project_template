import 'package:equatable/equatable.dart';

/// A legal document in force, as a row of the list.
class LegalDocumentSummary extends Equatable {
  const LegalDocumentSummary({
    required this.code,
    required this.version,
    required this.title,
    required this.effectiveAt,
  });

  final String code;
  final String version;
  final String title;
  final DateTime effectiveAt;

  @override
  List<Object?> get props => [code, version, title, effectiveAt];
}
