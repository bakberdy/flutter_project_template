import 'package:equatable/equatable.dart';

/// The text of one current consent document version, localized for the
/// interface language.
class LegalDocumentText extends Equatable {
  const LegalDocumentText({
    required this.title,
    required this.summary,
    required this.body,
  });

  final String title;

  /// Key terms, shown first (Markdown source).
  final String summary;

  /// Full text (Markdown source).
  final String body;

  /// What the sheet shows: the summary, then the full text.
  String get content =>
      [summary, body].where((part) => part.isNotEmpty).join('\n\n');

  /// The title of the document, or [fallback] when it has none.
  String titleOr(String fallback) => title.isEmpty ? fallback : title;

  @override
  List<Object?> get props => [title, summary, body];
}
