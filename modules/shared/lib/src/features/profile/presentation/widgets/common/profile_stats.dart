import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/localization/shared_localization_context_x.dart';
import 'package:shared/src/common/presentation/widgets/internal/product_fallback_width.dart';
import 'package:shared/src/features/profile/presentation/widgets/common/internal/attendance_meter.dart';
import 'package:shared/src/features/profile/presentation/widgets/common/profile_reputation.dart';

/// `Product/Shared/ProfileStats`: activity stats of a profile (BRQ-02 S1,
/// S2).
///
/// Gap 8: a row of two tiles — events created and events attended
/// (counted from attendance records, BRQ-02 R15) — then, when [reputation]
/// is given, the attendance rate (meter, or «—» and a note while pending;
/// «—» is the shared ARB placeholder glyph `profileRateUnavailable`)
/// and cancellations; then an optional `Shared/Link` Medium [howLabel]. A
/// tile: padding 16, gap 4, `Surface Container`, Corner/Large; value
/// `headline/large`, label `body/medium` and note `body/small` in `On
/// Surface Variant`. Labels are gender-neutral (BRQ-02 R3) and never say
/// "verified", "safe" or "checked" (R10). Without a width bound the block
/// takes the Figma 408.
class ProfileStats extends StatelessWidget {
  const ProfileStats({
    required this.created,
    required this.createdLabel,
    required this.attended,
    required this.attendedLabel,
    this.reputation,
    this.howLabel,
    this.onHow,
    super.key,
  });

  /// Figma `Created`.
  final String created;

  /// Figma `Created Label`, for example «встреч создано».
  final String createdLabel;

  /// Figma `Attended`.
  final String attended;

  /// Figma `Attended Label`, for example «посещено».
  final String attendedLabel;

  /// The second row; null omits it (BRQ-02 S1.2).
  final ProfileReputation? reputation;

  /// For example «Как считаем — только встречи с отметкой явки»; shown
  /// with [onHow]; empty hides it like null.
  final String? howLabel;
  final VoidCallback? onHow;

  @override
  Widget build(BuildContext context) {
    final reputation = this.reputation;
    final howLabel = this.howLabel;
    final onHow = this.onHow;
    final pending = reputation?.rate == RateState.pending;
    return ProductFallbackWidth(
      width: DsSize.productListWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: DsSpacing.spacing8,
        children: [
          _TileRow(
            start: _StatTile(value: created, label: createdLabel),
            end: _StatTile(value: attended, label: attendedLabel),
          ),
          if (reputation != null)
            _TileRow(
              start: _StatTile(
                value: pending
                    ? context.l10n.profileRateUnavailable
                    : reputation.rateValue ??
                          context.l10n.profileRateUnavailable,
                meterValue: pending ? null : reputation.rateMeterValue,
                label: reputation.rateLabel,
                note: reputation.rateNote,
              ),
              end: _StatTile(
                value: reputation.cancellations,
                label: reputation.cancellationsLabel,
                note: reputation.cancellationsNote,
              ),
            ),
          if (howLabel != null && howLabel.isNotEmpty && onHow != null)
            DsLink(label: howLabel, onPressed: onHow),
        ],
      ),
    );
  }
}

/// Two tiles side by side, gap 8, equal height.
class _TileRow extends StatelessWidget {
  const _TileRow({required this.start, required this.end});

  final Widget start;
  final Widget end;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: DsSpacing.spacing8,
      children: [
        Expanded(child: start),
        Expanded(child: end),
      ],
    ),
  );
}

/// One tile: value, optional meter, label and optional note, read as one.
class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.value,
    required this.label,
    this.meterValue,
    this.note,
  });

  final String value;
  final String label;
  final int? meterValue;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final text = context.dsText;
    final meterValue = this.meterValue;
    final note = this.note;
    return MergeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.surfaceContainer,
          borderRadius: DsShape.radiusLarge,
        ),
        child: Padding(
          padding: const EdgeInsets.all(DsSpacing.spacing16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: DsSpacing.spacing4,
            children: [
              Text(
                value,
                style: text.headlineLarge?.copyWith(color: scheme.onSurface),
              ),
              if (meterValue != null) AttendanceMeter(value: meterValue),
              Text(
                label,
                style: text.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              if (note != null)
                Text(
                  note,
                  style: text.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
