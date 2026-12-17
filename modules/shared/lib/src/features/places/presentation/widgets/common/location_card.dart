import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/localization/shared_localization_context_x.dart';
import 'package:shared/src/common/presentation/widgets/internal/product_cover.dart';
import 'package:shared/src/common/presentation/widgets/internal/product_fallback_width.dart';
import 'package:shared/src/features/places/presentation/widgets/common/internal/location_card_divider.dart';

/// `Product/Shared/LocationCard`: the one place card of the product — a
/// tile of the popular places, a row of the place picker of event creation
/// or the place of an event page (BRQ-04 S7).
///
/// `Surface Container Lowest`, 1 dp `Outline Variant` (selected: 2 dp
/// `Primary`), Corner/Large. The 112 high media edge to edge ([cover] or
/// the mountain art) with the [kindLabel] pill (`Surface`, Corner/Full,
/// `label/medium`) at its bottom-start; the body (padding 10 · 16 · 8 · 16,
/// gap 4): [title] (`title/medium`, one line), `MapPin` + [address]
/// (`body/small`, `On Surface Variant`), `Clock` + [hours] (`label/medium`),
/// [description] (`body/small`, `On Surface Variant`, one line); a dashed
/// divider and the footer (padding 8 · 16 · 10 · 16): `Plans` +
/// [activityLabel] in `Brand` and, when [selected], the `Primary` «Выбрано»
/// mark with `Check`. The tile of the feed
/// ([DsSize.locationCardTileWidth]) leaves address, hours and
/// description out.
///
/// Hours are informational (BRQ-04 R14): [hours] carries the date of the
/// last check in the screen's words, for example «Открыто круглосуточно ·
/// по данным на 12.11», never «проверено». Places cannot be saved
/// (decision L1). The card is one button ([onTap]) and announces whether
/// it is selected. Without a width bound the card takes the Figma 320.
class LocationCard extends StatelessWidget {
  const LocationCard({
    required this.title,
    this.activityLabel,
    this.kindLabel,
    this.cover,
    this.coverAlt,
    this.address,
    this.hours,
    this.description,
    this.selected = false,
    this.onTap,
    super.key,
  }) : assert(activityLabel != '', 'A place card needs an activity label');

  /// Figma `Title`.
  final String title;

  /// Figma `Activity count`, for example «8 ближайших встреч» or «Пока нет
  /// встреч» (decision L3); null when the count is not known, which leaves
  /// the footer out unless the card is [selected].
  final String? activityLabel;

  /// Figma `Kind`, for example «Природа · парк»; null hides the pill.
  final String? kindLabel;

  final ImageProvider? cover;
  final String? coverAlt;

  /// Figma `Address` (Show Address).
  final String? address;

  /// Figma `Hours` (Show Hours), with the "as of" date.
  final String? hours;

  /// Figma `Description` (Show Description).
  final String? description;

  /// Figma `Selection=Selected`: the place chosen for the event.
  final bool selected;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final onTap = this.onTap;
    final hasFooter = activityLabel != null || selected;
    const shape = DsShape.shapeLarge;
    final body = Ink(
      color: scheme.surfaceContainerLowest,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _Media(cover: cover, alt: coverAlt, kindLabel: kindLabel),
          _Body(
            title: title,
            address: address,
            hours: hours,
            description: description,
          ),
          if (hasFooter) ...[
            const LocationCardDivider(),
            _Footer(activityLabel: activityLabel, selected: selected),
          ],
        ],
      ),
    );
    final card = onTap == null
        ? Semantics(
            container: true,
            // A static card is not selectable: announce only a selection.
            selected: selected ? true : null,
            child: Material(
              type: MaterialType.transparency,
              shape: shape,
              clipBehavior: Clip.antiAlias,
              child: body,
            ),
          )
        : DsPressable(
            onPressed: onTap,
            selected: selected,
            shape: shape,
            padding: EdgeInsets.zero,
            child: body,
          );
    return ProductFallbackWidth(
      width: DsSize.locationCardWidth,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: ShapeDecoration(
          shape: shape.copyWith(
            side: BorderSide(
              color: selected ? scheme.primary : scheme.outlineVariant,
              width: selected ? DsSize.strokeEmphasized : DsSize.strokeDefault,
            ),
          ),
        ),
        child: card,
      ),
    );
  }
}

/// The cover, 112 high, with the kind pill.
class _Media extends StatelessWidget {
  const _Media({
    required this.cover,
    required this.alt,
    required this.kindLabel,
  });

  final ImageProvider? cover;
  final String? alt;
  final String? kindLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final kindLabel = this.kindLabel;
    return SizedBox(
      height: DsSize.locationCardMedia,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ProductCover(image: cover, alt: alt),
          if (kindLabel != null && kindLabel.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(DsSpacing.spacing8),
              child: Align(
                alignment: AlignmentDirectional.bottomStart,
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: scheme.surface,
                    shape: DsShape.shapeFull,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: DsSpacing.spacing12,
                      vertical: DsSpacing.spacing4,
                    ),
                    child: Text(
                      kindLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.dsText.labelMedium?.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Title, address, hours and description.
class _Body extends StatelessWidget {
  const _Body({
    required this.title,
    required this.address,
    required this.hours,
    required this.description,
  });

  final String title;
  final String? address;
  final String? hours;
  final String? description;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final text = context.dsText;
    final address = this.address;
    final hours = this.hours;
    final description = this.description;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        DsSpacing.spacing16,
        DsSpacing.spacing10,
        DsSpacing.spacing16,
        DsSpacing.spacing8,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: DsSpacing.spacing4,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.titleMedium?.copyWith(color: scheme.onSurface),
          ),
          if (address != null && address.isNotEmpty)
            _IconLine(
              icon: DsIcons.mapPin,
              text: address,
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          if (hours != null && hours.isNotEmpty)
            _IconLine(
              icon: DsIcons.clock,
              text: hours,
              style: text.labelMedium?.copyWith(color: scheme.onSurface),
            ),
          if (description != null && description.isNotEmpty)
            Text(
              description,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
        ],
      ),
    );
  }
}

/// A 16 `On Surface Variant` glyph centred on a wrapping line, gap 8.
class _IconLine extends StatelessWidget {
  const _IconLine({
    required this.icon,
    required this.text,
    required this.style,
  });

  final DsIcons icon;
  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Row(
    spacing: DsSpacing.spacing8,
    children: [
      DsIcon(
        icon,
        size: DsSize.iconSmall,
        color: context.dsColors.onSurfaceVariant,
      ),
      Expanded(child: Text(text, style: style)),
    ],
  );
}

/// Activity count and the selected mark.
class _Footer extends StatelessWidget {
  const _Footer({required this.activityLabel, required this.selected});

  final String? activityLabel;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final activityLabel = this.activityLabel;
    final scheme = context.dsColors;
    final text = context.dsText;
    final brand = context.dsBrand.brand;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        DsSpacing.spacing16,
        DsSpacing.spacing8,
        DsSpacing.spacing16,
        DsSpacing.spacing10,
      ),
      child: Row(
        spacing: DsSpacing.spacing8,
        children: [
          Expanded(
            child: activityLabel == null
                ? const SizedBox.shrink()
                : Row(
                    spacing: DsSpacing.spacing8,
                    children: [
                      DsIcon(
                        DsIcons.plansOutline,
                        size: DsSize.iconSmall,
                        color: brand,
                      ),
                      Expanded(
                        child: Text(
                          activityLabel,
                          style: text.labelMedium?.copyWith(color: brand),
                        ),
                      ),
                    ],
                  ),
          ),
          if (selected)
            Flexible(
              child: ExcludeSemantics(
                // The card announces its selection itself.
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: scheme.primary,
                    shape: DsShape.shapeFull,
                  ),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      DsSpacing.spacing8,
                      DsSpacing.spacing4,
                      DsSpacing.spacing12,
                      DsSpacing.spacing4,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: DsSpacing.spacing4,
                      children: [
                        DsIcon(
                          DsIcons.check,
                          size: DsSize.iconSmall,
                          color: scheme.onPrimary,
                        ),
                        Flexible(
                          child: Text(
                            context.l10n.locationSelected,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.labelMedium?.copyWith(
                              color: scheme.onPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
