import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/presentation/widgets/internal/product_fallback_width.dart';

/// `Product/Shared/AttendanceSummary`: the attendance summary for the
/// organizer on an event page (BRQ-06 S2 step 2) — [title] in
/// `title/medium` and an optional [hint] in `body/medium` `On Surface
/// Variant`, gap 4, no background or padding.
///
/// The screen passes «Отмечено N из M» until end + 24 h, «Пришли N из M»
/// after it, or «Явка не отмечена». Never a percent (BRQ-06 R8). Without a
/// width bound it takes the Figma 408.
class AttendanceSummary extends StatelessWidget {
  const AttendanceSummary({required this.title, this.hint, super.key});

  /// Figma `Title`.
  final String title;

  /// Figma `Hint`; null is `Show Hint=false`.
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final text = context.dsText;
    final hint = this.hint;
    return ProductFallbackWidth(
      width: DsSize.productListWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: DsSpacing.spacing4,
        children: [
          Text(
            title,
            style: text.titleMedium?.copyWith(color: scheme.onSurface),
          ),
          if (hint != null)
            Text(
              hint,
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
        ],
      ),
    );
  }
}
