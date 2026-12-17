import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/presentation/widgets/internal/product_fallback_width.dart';

/// Figma `Status` of `Product/Shared/RequestRow` (BRQ-02 4.6 request
/// states); each has its status label tone.
enum RequestStatus {
  /// Info.
  underReview(DsStatusTone.info),

  /// Success.
  approved(DsStatusTone.success),

  /// Error.
  rejected(DsStatusTone.error),

  /// Neutral.
  cancelled(DsStatusTone.neutral),

  /// Success.
  done(DsStatusTone.success);

  const RequestStatus(this.tone);

  /// Tone of the `Shared/StatusLabel` of the row.
  final DsStatusTone tone;
}

/// `Product/Shared/RequestRow`: one request in «Мои заявки» (BRQ-02 S8) —
/// an appeal, a report or a complaint.
///
/// Padding 12 · 16, gap 12: the copy column (gap 4) with [type]
/// (`label/medium`, `On Surface Variant`), [subject] (`body/large`), [meta]
/// (`body/small`, `On Surface Variant`) and the [statusLabel] in the tone of
/// [status]; with [onTap] the whole row is a button with a trailing
/// `Arrow Forward`. [showDivider] draws `Shared/Divider` Inset Start under
/// the row (off on the last row). Texts wrap. Without a width bound the row
/// takes the Figma 408.
class RequestRow extends StatelessWidget {
  const RequestRow({
    required this.type,
    required this.subject,
    required this.status,
    required this.statusLabel,
    this.meta,
    this.showDivider = true,
    this.onTap,
    super.key,
  }) : assert(statusLabel != '', 'A request row needs a status label');

  /// Figma `Type`, for example «Апелляция · KZ-2026-000123».
  final String type;

  /// Figma `Subject`.
  final String subject;

  /// Figma `Meta` (dates, formatted by the screen); null hides it.
  final String? meta;

  final RequestStatus status;

  /// Text of the status label, for example «На рассмотрении».
  final String statusLabel;

  /// Figma `Show Divider`.
  final bool showDivider;

  /// Opens the request.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final text = context.dsText;
    final meta = this.meta;
    final onTap = this.onTap;
    final content = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: DsSpacing.spacing16,
        vertical: DsSpacing.spacing12,
      ),
      child: Row(
        spacing: DsSpacing.spacing12,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              spacing: DsSpacing.spacing4,
              children: [
                Text(
                  type,
                  style: text.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  subject,
                  style: text.bodyLarge?.copyWith(color: scheme.onSurface),
                ),
                if (meta != null)
                  Text(
                    meta,
                    style: text.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                DsStatusLabel(label: statusLabel, tone: status.tone),
              ],
            ),
          ),
          if (onTap != null)
            // Arrows point to the end: mirrored in RTL.
            Transform.flip(
              flipX: Directionality.of(context) == TextDirection.rtl,
              child: DsIcon(
                DsIcons.arrowForward,
                color: scheme.onSurface,
              ),
            ),
        ],
      ),
    );
    return ProductFallbackWidth(
      width: DsSize.productListWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (onTap == null)
            content
          else
            DsPressable(
              onPressed: onTap,
              shape: DsShape.shapeNone,
              padding: EdgeInsets.zero,
              child: content,
            ),
          if (showDivider) const DsDivider(inset: DsDividerInset.start),
        ],
      ),
    );
  }
}
