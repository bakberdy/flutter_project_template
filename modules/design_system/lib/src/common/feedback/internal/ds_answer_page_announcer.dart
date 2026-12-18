import 'dart:async';

import 'package:design_system/src/common/feedback/ds_answer_page.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

/// Announces [message] once when the page around it goes from
/// [DsAnswerPageStatus.loading] to a result, so screen-reader users hear
/// the outcome of the work they waited for. The loading copy itself is a
/// live region; a result shown directly is read with the page.
class DsAnswerPageAnnouncer extends StatefulWidget {
  const DsAnswerPageAnnouncer({
    required this.status,
    required this.message,
    required this.child,
    super.key,
  });

  final DsAnswerPageStatus status;
  final String message;
  final Widget child;

  @override
  State<DsAnswerPageAnnouncer> createState() => _DsAnswerPageAnnouncerState();
}

class _DsAnswerPageAnnouncerState extends State<DsAnswerPageAnnouncer> {
  @override
  void didUpdateWidget(DsAnswerPageAnnouncer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.status == DsAnswerPageStatus.loading &&
        widget.status != DsAnswerPageStatus.loading) {
      unawaited(
        SemanticsService.sendAnnouncement(
          View.of(context),
          widget.message,
          Directionality.of(context),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
