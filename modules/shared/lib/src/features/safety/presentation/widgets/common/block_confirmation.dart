import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/presentation/widgets/internal/product_fallback_width.dart';

/// Figma `Status` of `Product/Shared/BlockConfirmation`.
enum BlockStatus {
  /// Asks to confirm: destructive «Заблокировать» and «Отмена».
  confirm,

  /// The block applied: «Готово» and the optional «Также пожаловаться».
  blocked,
}

/// `Product/Shared/BlockConfirmation`: confirming and completing the
/// "Block `name`" action from a profile, a participant list or a chat
/// message (BRQ-11 S3, R6; BRQ-09 S3).
///
/// Content only (decision C1): the screen puts it into `DsDialog` or
/// `DsBottomSheet`. Column gap 16: `Shared/Avatar` Large ([avatar] or
/// the initials of [name]), [title] (`headline/small`, a header), [name]
/// (`title/medium`), [body] (`body/medium`, `On Surface Variant`: the
/// effects of the block, R6). Confirm: full-width `Button/Primary`
/// Destructive [confirmLabel] (loading while [blocking]; a block needs the
/// network) and `Button/Outlined` [cancelLabel]. Blocked: `Button/Primary`
/// [doneLabel] and, with [reportLabel], a `Button/Text` that files a report
/// ("Also report" is offered separately, R6; decision B1). The Undo
/// snackbar is the screen's. Each status asserts its way out (Cancel,
/// Done); the blocked title is a live region. Without a width bound it
/// takes the Figma 358.
class BlockConfirmation extends StatelessWidget {
  const BlockConfirmation({
    required this.status,
    required this.title,
    required this.name,
    required this.body,
    this.avatar,
    this.confirmLabel,
    this.onConfirm,
    this.blocking = false,
    this.cancelLabel,
    this.onCancel,
    this.doneLabel,
    this.onDone,
    this.reportLabel,
    this.onReport,
    super.key,
  }) : assert(
         status == BlockStatus.blocked ||
             (cancelLabel != null && cancelLabel != '' && onCancel != null),
         'Confirm needs Cancel as its way out',
       ),
       assert(
         status == BlockStatus.confirm ||
             (doneLabel != null && doneLabel != '' && onDone != null),
         'Blocked needs Done as its way out',
       );

  final BlockStatus status;

  /// «Заблокировать пользователя?» / «Пользователь заблокирован».
  final String title;

  /// Figma `Name`.
  final String name;
  final ImageProvider? avatar;
  final String body;

  /// «Заблокировать» (confirm).
  final String? confirmLabel;
  final VoidCallback? onConfirm;
  final bool blocking;

  /// «Отмена» (confirm).
  final String? cancelLabel;
  final VoidCallback? onCancel;

  /// «Готово» (blocked).
  final String? doneLabel;
  final VoidCallback? onDone;

  /// «Также пожаловаться» (blocked); hidden without [onReport].
  final String? reportLabel;
  final VoidCallback? onReport;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final text = context.dsText;
    final confirm = status == BlockStatus.confirm;
    final confirmLabel = confirm ? this.confirmLabel : null;
    final cancelLabel = confirm ? this.cancelLabel : null;
    final doneLabel = confirm ? null : this.doneLabel;
    final reportLabel = confirm ? null : this.reportLabel;
    bool shown(String? label, VoidCallback? callback) =>
        label != null && label.isNotEmpty && callback != null;
    return ProductFallbackWidth(
      width: DsSize.productCardWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: DsSpacing.spacing16,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: DsAvatar(
              size: DsAvatarSize.large,
              image: avatar,
              name: name,
              excludeFromSemantics: true,
            ),
          ),
          Semantics(
            header: true,
            // The result is announced as it appears, like `ReportSent`.
            liveRegion: !confirm,
            child: Text(
              title,
              style: text.headlineSmall?.copyWith(color: scheme.onSurface),
            ),
          ),
          Text(
            name,
            style: text.titleMedium?.copyWith(color: scheme.onSurface),
          ),
          Text(
            body,
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          if (confirmLabel != null && shown(confirmLabel, onConfirm))
            DsButton(
              label: confirmLabel,
              onPressed: onConfirm,
              tone: DsActionTone.destructive,
              loading: blocking,
            ),
          if (cancelLabel != null && shown(cancelLabel, onCancel))
            DsButton(
              label: cancelLabel,
              onPressed: blocking ? null : onCancel,
              type: DsButtonType.outlined,
            ),
          if (doneLabel != null && shown(doneLabel, onDone))
            DsButton(label: doneLabel, onPressed: onDone),
          if (reportLabel != null && shown(reportLabel, onReport))
            DsButton(
              label: reportLabel,
              onPressed: onReport,
              type: DsButtonType.text,
            ),
        ],
      ),
    );
  }
}
