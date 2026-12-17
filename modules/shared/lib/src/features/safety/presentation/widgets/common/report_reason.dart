import 'package:flutter/foundation.dart';

/// One category of `Product/Shared/ReportForm` (BRQ-11 R1, for example
/// R1 «Угроза или опасное поведение»): an [id] the screen maps back to the
/// category and its [label].
@immutable
class ReportReason {
  const ReportReason({required this.id, required this.label})
    : assert(label != '', 'A reason needs a label');

  final String id;
  final String label;

  @override
  bool operator ==(Object other) =>
      other is ReportReason && other.id == id && other.label == label;

  @override
  int get hashCode => Object.hash(id, label);
}
