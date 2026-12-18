import 'package:equatable/equatable.dart';

/// One legal document in one language: the short summary and the full text,
/// both Markdown.
class LegalDocument extends Equatable {
  const LegalDocument({
    required this.code,
    required this.language,
    required this.version,
    required this.title,
    required this.summary,
    required this.body,
    required this.effectiveAt,
  });

  final String code;

  /// `ru`, `kk` or `en`: the language the text was asked in.
  final String language;
  final String version;
  final String title;
  final String summary;
  final String body;
  final DateTime effectiveAt;

  @override
  List<Object?> get props => [
    code,
    language,
    version,
    title,
    summary,
    body,
    effectiveAt,
  ];
}
