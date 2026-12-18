/// A legal document as a data source reports it, in the requested language.
class LegalDocumentModel {
  const LegalDocumentModel({
    required this.code,
    required this.version,
    required this.title,
    required this.summary,
    required this.body,
    required this.effectiveAt,
  });

  /// Reads the saved copy written by [toJson].
  factory LegalDocumentModel.fromJson(Map<String, dynamic> json) =>
      LegalDocumentModel(
        code: json['code'] as String,
        version: json['version'] as String,
        title: json['title'] as String,
        summary: json['summary'] as String,
        body: json['body'] as String,
        effectiveAt: DateTime.parse(json['effective_at'] as String),
      );

  /// A stable identifier of the document, for example `terms`.
  final String code;
  final String version;
  final String title;

  /// A few Markdown sentences that say what the document is about.
  final String summary;

  /// The full text in Markdown.
  final String body;

  /// The moment the version took effect.
  final DateTime effectiveAt;

  /// The form the device keeps for offline reading.
  Map<String, Object?> toJson() => {
    'code': code,
    'version': version,
    'title': title,
    'summary': summary,
    'body': body,
    'effective_at': effectiveAt.toUtc().toIso8601String(),
  };
}
