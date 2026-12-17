import 'package:equatable/equatable.dart';

/// The text of one current legal document version (contract
/// `LegalDocumentResponse`), localized for the interface language.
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

  @override
  List<Object?> get props => [title, summary, body];
}
