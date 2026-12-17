import 'package:core/core.dart';

/// `DOCUMENT_VERSION_NOT_CURRENT`: a document shown is no longer the
/// current version (BRQ-14 S2.3).
final class DocumentVersionNotCurrentFailure extends Failure {
  const DocumentVersionNotCurrentFailure({
    required super.source,
    super.details,
  });
}
