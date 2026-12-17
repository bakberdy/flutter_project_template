import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// One label and value of `CaseFacts`.
@immutable
class CaseFact {
  const CaseFact({
    required this.label,
    required this.value,
    this.isAlert = false,
  });

  /// "Category", "Reporter e-mail"; written by the caller.
  final String label;

  /// The value in the interface language, or the caller's dash.
  final String value;

  /// The value is drawn in the error colour (an overdue deadline); the
  /// text itself must still say so: colour is never the only cue.
  final bool isAlert;

  @override
  bool operator ==(Object other) =>
      other is CaseFact &&
      other.label == label &&
      other.value == value &&
      other.isAlert == isAlert;

  @override
  int get hashCode => Object.hash(label, value, isAlert);
}

/// `Product/Desktop/Moderation/CaseFacts`: label and value pairs of the case
/// view of the Web Admin (admin app only), the label over the value, in as
/// many columns as fit [minColumnWidth] (BRQ-13 S1 step 3). Each pair is one
/// semantics node reading "label, value". Long values wrap and are never
/// cut.
class CaseFacts extends StatelessWidget {
  const CaseFacts({
    required this.facts,
    this.minColumnWidth = 240,
    this.emphasized = false,
    super.key,
  });

  final List<CaseFact> facts;
  final double minColumnWidth;

  /// The values are the main figures of the page (totals): `headline/small`
  /// under a `body/medium` label.
  final bool emphasized;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final available = constraints.maxWidth.isFinite
          ? constraints.maxWidth
          : minColumnWidth;
      final columns = (available / minColumnWidth).floor().clamp(1, 4);
      final width = (available - (columns - 1) * DsSpacing.spacing16) / columns;
      return Wrap(
        spacing: DsSpacing.spacing16,
        runSpacing: DsSpacing.spacing12,
        children: [
          for (final fact in facts)
            SizedBox(
              width: width,
              child: _Fact(fact: fact, emphasized: emphasized),
            ),
        ],
      );
    },
  );
}

class _Fact extends StatelessWidget {
  const _Fact({required this.fact, required this.emphasized});

  final CaseFact fact;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final text = context.dsText;
    return Semantics(
      container: true,
      label: '${fact.label}, ${fact.value}',
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: DsSpacing.spacing2,
          children: [
            Text(
              fact.label,
              style: (emphasized ? text.bodyMedium : text.labelSmall)?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            Text(
              fact.value,
              style: (emphasized ? text.headlineSmall : text.bodyMedium)
                  ?.copyWith(
                    color: fact.isAlert ? scheme.error : scheme.onSurface,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
