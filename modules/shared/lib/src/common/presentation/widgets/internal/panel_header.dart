import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Header of the product panels and pickers: the [title] (a header for
/// screen readers) with an optional [subtitle] (`body/small`, `On Surface
/// Variant`) and the Close `Shared/IconButton` Text at the end (gap 12).
class PanelHeader extends StatelessWidget {
  const PanelHeader({
    required this.title,
    required this.titleStyle,
    required this.onClose,
    this.subtitle,
    super.key,
  });

  final String title;

  /// `title/large` (mobile, desktop filter panel) or `headline/small`
  /// (desktop picker).
  final TextStyle? titleStyle;
  final String? subtitle;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final subtitle = this.subtitle;
    return Row(
      spacing: DsSpacing.spacing12,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            spacing: DsSpacing.spacing4,
            children: [
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: titleStyle?.copyWith(color: scheme.onSurface),
                ),
              ),
              if (subtitle != null && subtitle.isNotEmpty)
                Text(
                  subtitle,
                  style: context.dsText.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        DsIconButton(
          icon: DsIcons.close,
          semanticLabel: context.designL10n.appBarClose,
          type: DsButtonType.text,
          onPressed: onClose,
        ),
      ],
    );
  }
}
