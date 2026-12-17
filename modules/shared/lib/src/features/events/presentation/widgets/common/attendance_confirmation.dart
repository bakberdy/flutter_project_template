import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/presentation/widgets/internal/product_fallback_width.dart';

/// Figma `Status` of `Product/Shared/AttendanceConfirmation`, limited to
/// the Attendance Confirmation states of BRQ-05 4.6 (`none`, `confirmed`,
/// plus the closed window of R7), with the heading glyph and its colour.
/// Figma's `Declined` is not a confirmation state (BRQ-05 has Leave, S5,
/// which removes the participation) and is left out.
enum AttendanceStatus {
  /// The window is open (start − 24 h … start): deadline pill, confirm and
  /// «Не смогу прийти» (= Leave, BRQ-05 S5; decision A1). `Clock`.
  pending(DsIcons.clock, _Glyph.onSurfaceVariant),

  /// The user confirmed. `Status/Success`.
  confirmed(DsIcons.statusSuccess, _Glyph.onSurface),

  /// The window ended without an answer; the action opens the event, never
  /// a private message (decision A2). `Warning`.
  expired(DsIcons.warning, _Glyph.onSurface);

  const AttendanceStatus(this.icon, this._glyph);

  /// The 32 heading glyph.
  final DsIcons icon;
  final _Glyph _glyph;
}

enum _Glyph { onSurface, onSurfaceVariant }

/// `Product/Shared/AttendanceConfirmation`: the pre-event prompt to confirm
/// attendance (BRQ-05 S4).
///
/// Column padding 24, gap 16, `Surface Container`, Corner/Large: the
/// heading row (32 glyph of [status] + [title] `title/large`), [eventTitle]
/// (`title/medium`), [body] (`body/medium`, `On Surface Variant`); in
/// `pending` the [deadline] pill (`label/medium`, Corner/Full; the window
/// always ends at start, BRQ-05 R7) and two full-width Small buttons:
/// `Button/Primary` [primaryLabel] (confirm) and `Button/Outlined`
/// [secondaryLabel] («Не смогу прийти»: the screen opens the Leave
/// confirmation dialog, BRQ-05 S5). Other statuses show only the primary
/// button, for example «Открыть встречу». A button without its label or
/// its callback is hidden. Every text is the screen's (copy
/// uses «вы»). Without a width bound the card takes the Figma 358.
class AttendanceConfirmation extends StatelessWidget {
  const AttendanceConfirmation({
    required this.status,
    required this.title,
    required this.eventTitle,
    required this.body,
    this.deadline,
    this.primaryLabel,
    this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
    super.key,
  });

  final AttendanceStatus status;

  /// For example «Встреча через 60 минут».
  final String title;

  /// Figma `Event`.
  final String eventTitle;

  /// Figma body text.
  final String body;

  /// Deadline pill (pending only), for example «Ответить до 08:00».
  final String? deadline;

  /// For example «Да, я иду» (pending) or «Открыть встречу».
  final String? primaryLabel;
  final VoidCallback? onPrimary;

  /// «Не смогу прийти» (pending only).
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final text = context.dsText;
    final pending = status == AttendanceStatus.pending;
    final deadline = pending ? this.deadline : null;
    final primaryLabel = this.primaryLabel;
    final secondaryLabel = pending ? this.secondaryLabel : null;
    return ProductFallbackWidth(
      width: DsSize.productCardWidth,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: scheme.surfaceContainer,
          shape: DsShape.shapeLarge,
        ),
        child: Padding(
          padding: const EdgeInsets.all(DsSpacing.spacing24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            spacing: DsSpacing.spacing16,
            children: [
              Row(
                spacing: DsSpacing.spacing12,
                children: [
                  DsIcon(
                    status.icon,
                    size: DsSize.iconLarge,
                    color: switch (status._glyph) {
                      _Glyph.onSurface => scheme.onSurface,
                      _Glyph.onSurfaceVariant => scheme.onSurfaceVariant,
                    },
                  ),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        title,
                        style: text.titleLarge?.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                eventTitle,
                style: text.titleMedium?.copyWith(color: scheme.onSurface),
              ),
              Text(
                body,
                style: text.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              if (deadline != null && deadline.isNotEmpty)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: scheme.surfaceContainerHighest,
                      shape: DsShape.shapeFull,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(DsSpacing.spacing8),
                      child: Text(
                        deadline,
                        style: text.labelMedium?.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                  ),
                ),
              if (primaryLabel != null &&
                  primaryLabel.isNotEmpty &&
                  onPrimary != null)
                DsButton(
                  label: primaryLabel,
                  size: DsButtonSize.small,
                  onPressed: onPrimary,
                ),
              if (secondaryLabel != null &&
                  secondaryLabel.isNotEmpty &&
                  onSecondary != null)
                DsButton(
                  label: secondaryLabel,
                  type: DsButtonType.outlined,
                  size: DsButtonSize.small,
                  onPressed: onSecondary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
