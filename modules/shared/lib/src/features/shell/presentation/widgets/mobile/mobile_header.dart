import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/branding/brand_wordmark.dart';
import 'package:shared/src/common/localization/shared_localization_context_x.dart';

/// `Product/Mobile/Header`: the top of a main section of the app — the
/// brand wordmark, an optional greeting, the city and actions.
///
/// A row on `Surface` with padding 16 and gap 16 under the top safe area:
/// the wordmark (`headline/medium`, Figma `Show Logo`), [greeting]
/// (`title/large-emphasized`, filling the row, two lines at most; Figma
/// `Show Greeting` / `Greeting`), [city] (`MapPin` 20 and `body/medium`,
/// Figma `City`, at most half the row) and [actions]. With [onCityPressed]
/// the city is a `DsPressable` (at least 48 high, standard state layers and
/// focus ring) with the hint «Выбрать город». Without a width bound the
/// header takes the Figma 440.
/// Sections are switched only by `BottomNavigation`; tabs inside a
/// section belong to the screen content.
class MobileHeader extends StatelessWidget {
  const MobileHeader({
    this.showLogo = true,
    this.greeting,
    this.city,
    this.onCityPressed,
    this.actions = const [],
    super.key,
  });

  /// Figma `Show Logo`.
  final bool showLogo;

  /// Figma `Greeting`; null is `Show Greeting=false`.
  final String? greeting;

  /// Figma `City`; null hides the city.
  final String? city;

  final VoidCallback? onCityPressed;

  /// Trailing actions, for example `DsIconButton`s.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final greeting = this.greeting;
    final city = this.city;
    return ColoredBox(
      color: scheme.surface,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.all(DsSpacing.spacing16),
          child: LayoutBuilder(
            builder: (context, constraints) => SizedBox(
              width: constraints.hasBoundedWidth
                  ? null
                  : DsSize.referenceWidthMobile - 2 * DsSpacing.spacing16,
              child: Row(
                spacing: DsSpacing.spacing16,
                children: [
                  Expanded(
                    child: Row(
                      spacing: DsSpacing.spacing16,
                      children: [
                        if (showLogo)
                          Flexible(
                            child: Semantics(
                              header: true,
                              child: Text(
                                brandWordmark,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.dsText.headlineMedium?.copyWith(
                                  color: scheme.onSurface,
                                ),
                              ),
                            ),
                          ),
                        if (greeting != null)
                          Expanded(
                            child: Text(
                              greeting,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: context.dsTextEmphasized.titleLarge
                                  .copyWith(color: scheme.onSurface),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (city != null)
                    // At most half the row, so the wordmark and the greeting
                    // keep room at large text sizes.
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth:
                            (constraints.hasBoundedWidth
                                ? constraints.maxWidth
                                : DsSize.referenceWidthMobile) /
                            2,
                      ),
                      child: _City(city: city, onPressed: onCityPressed),
                    ),
                  ...actions,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Figma `City`: `MapPin` 20, gap 4, the city name in `body/medium`.
class _City extends StatelessWidget {
  const _City({required this.city, required this.onPressed});

  final String city;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: DsSpacing.spacing4,
      children: [
        DsIcon(
          DsIcons.mapPin,
          size: DsSize.headerCityIcon,
          color: scheme.onSurface,
        ),
        Flexible(
          child: Text(
            city,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.dsText.bodyMedium?.copyWith(
              color: scheme.onSurface,
            ),
          ),
        ),
      ],
    );
    final onPressed = this.onPressed;
    if (onPressed == null) return content;
    return DsPressable(
      onPressed: onPressed,
      semanticHint: context.l10n.shellCityHint,
      child: content,
    );
  }
}
