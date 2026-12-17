import 'package:core/core.dart';

/// The system could not open the download link of the export.
final class ExportLinkNotOpenedFailure extends Failure {
  const ExportLinkNotOpenedFailure({required super.source, super.details});
}
