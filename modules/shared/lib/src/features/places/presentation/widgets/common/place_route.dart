import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/localization/shared_localization_context_x.dart';
import 'package:shared/src/common/presentation/widgets/internal/product_fallback_width.dart';

/// `Product/Shared/PlaceRoute`: where an event takes place and the way
/// there (BRQ-14 S3).
///
/// Column gap 12: the labels (gap 8; an empty label counts as none), each
/// with its distinct glyph (BRQ-14 AC7), [meetLabel] («Сбор: …») and
/// [visitLabel] («Активность: …»), then the `Button/Outlined` Small
/// [routeLabel]. [onRoute] opens another app with the destination: the app
/// shows no map and draws no route. For a private event and a non-member the
/// screen leaves the component out (BRQ-14 A7). Without a width bound the
/// block takes 560.
class PlaceRoute extends StatelessWidget {
  const PlaceRoute({
    this.meetLabel,
    this.visitLabel,
    this.routeLabel,
    this.onRoute,
    super.key,
  });

  /// For example «Сбор: парковка у Медеу».
  final String? meetLabel;

  /// For example «Активность: Көк-Жайлау».
  final String? visitLabel;

  /// For example «Маршрут»; hidden without [onRoute].
  final String? routeLabel;
  final VoidCallback? onRoute;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final brand = context.dsBrand;
    final meetLabel = this.meetLabel ?? '';
    final visitLabel = this.visitLabel ?? '';
    final routeLabel = this.routeLabel ?? '';
    final onRoute = this.onRoute;
    return ProductFallbackWidth(
      width: DsSize.productPanelWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: DsSpacing.spacing12,
        children: [
          if (meetLabel.isNotEmpty || visitLabel.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              spacing: DsSpacing.spacing8,
              children: [
                if (meetLabel.isNotEmpty)
                  _PlaceLabel(
                    icon: DsIcons.person,
                    fill: scheme.primary,
                    content: scheme.onPrimary,
                    label: meetLabel,
                  ),
                if (visitLabel.isNotEmpty)
                  _PlaceLabel(
                    icon: DsIcons.mapPin,
                    fill: brand.brand,
                    content: brand.onBrand,
                    label: visitLabel,
                  ),
              ],
            ),
          if (routeLabel.isNotEmpty && onRoute != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: DsButton(
                label: routeLabel,
                type: DsButtonType.outlined,
                size: DsButtonSize.small,
                trailingIcon: DsIcons.openInNew,
                semanticHint: context.l10n.mapRouteHint,
                expand: false,
                onPressed: onRoute,
              ),
            ),
        ],
      ),
    );
  }
}

/// A place label (`body/medium`) after its glyph on a [fill] circle; the
/// glyph is decorative, the label names the place.
class _PlaceLabel extends StatelessWidget {
  const _PlaceLabel({
    required this.icon,
    required this.fill,
    required this.content,
    required this.label,
  });

  final DsIcons icon;
  final Color fill;
  final Color content;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    spacing: DsSpacing.spacing8,
    children: [
      ExcludeSemantics(
        child: SizedBox.square(
          dimension: DsSize.placeLabelMarker,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: fill,
              shape: const CircleBorder(),
            ),
            child: Center(
              child: DsIcon(
                icon,
                size: DsSize.iconSmall,
                color: content,
              ),
            ),
          ),
        ),
      ),
      Expanded(
        child: Text(
          label,
          style: context.dsText.bodyMedium?.copyWith(
            color: context.dsColors.onSurface,
          ),
        ),
      ),
    ],
  );
}
