/// One row of the list of legal documents.
class LegalDocumentSummaryModel {
  const LegalDocumentSummaryModel({
    required this.code,
    required this.version,
    required this.title,
    required this.effectiveAt,
  });

  /// Reads the saved copy written by [toJson].
  factory LegalDocumentSummaryModel.fromJson(Map<String, dynamic> json) =>
      LegalDocumentSummaryModel(
        code: json['code'] as String,
        version: json['version'] as String,
        title: json['title'] as String,
        effectiveAt: DateTime.parse(json['effective_at'] as String),
      );

  final String code;
  final String version;
  final String title;
  final DateTime effectiveAt;

  /// The form the device keeps for offline reading.
  Map<String, Object?> toJson() => {
    'code': code,
    'version': version,
    'title': title,
    'effective_at': effectiveAt.toUtc().toIso8601String(),
  };
}
