import 'package:equatable/equatable.dart';

/// The text of one consent document.
class LegalDocumentTextModel extends Equatable {
  const LegalDocumentTextModel({
    required this.title,
    required this.summary,
    required this.body,
  });

  final String title;

  /// Key terms, in Markdown.
  final String summary;

  /// Full text, in Markdown.
  final String body;

  @override
  List<Object?> get props => [title, summary, body];
}
