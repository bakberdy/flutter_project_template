import 'package:equatable/equatable.dart';

/// One legal document in one language: the short summary and the full text,
/// both Markdown. The language is the one `LegalDocumentDetails` names.
class LegalDocument extends Equatable {
  const LegalDocument({
    required this.code,
    required this.version,
    required this.title,
    required this.summary,
    required this.body,
    required this.effectiveAt,
  });

  final String code;
  final String version;
  final String title;
  final String summary;
  final String body;
  final DateTime effectiveAt;

  @override
  List<Object?> get props => [
    code,
    version,
    title,
    summary,
    body,
    effectiveAt,
  ];
}
