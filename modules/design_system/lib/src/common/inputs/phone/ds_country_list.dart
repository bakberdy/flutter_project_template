import 'package:design_system/gen/l10n/design_system_localizations.dart';
import 'package:design_system/src/common/inputs/internal/ds_country_flag.dart';
import 'package:design_system/src/common/inputs/phone/ds_country.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/icons/ds_icon.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// The country choice of `Shared/PhoneField`: one row per country with its
/// flag, localized name, dial code and a check on the selected one.
///
/// Holds no overlay: the caller places it in a bottom sheet (mobile) or a
/// menu (admin) and closes that in [onSelected]. Rows are 56 high, fill the
/// width and wrap long names.
class DsCountryList extends StatelessWidget {
  const DsCountryList({
    required this.selected,
    required this.onSelected,
    this.countries = DsCountry.values,
    super.key,
  });

  final DsCountry? selected;
  final ValueChanged<DsCountry> onSelected;
  final List<DsCountry> countries;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final country in countries)
        _CountryRow(
          country: country,
          selected: country == selected,
          onTap: () => onSelected(country),
        ),
    ],
  );
}

class _CountryRow extends StatelessWidget {
  const _CountryRow({
    required this.country,
    required this.selected,
    required this.onTap,
  });

  final DsCountry country;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = DesignSystemLocalizations.of(context);
    final scheme = context.dsColors;
    final text = context.dsText;
    final name = country.localizedName(l10n);

    return Semantics(
      container: true,
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: '$name ${country.dialCode}',
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        splashFactory: NoSplash.splashFactory,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: DsSize.listItem56),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: DsSpacing.spacing16,
              vertical: DsSpacing.spacing8,
            ),
            child: Row(
              spacing: DsSpacing.spacing16,
              children: [
                DsCountryFlag(country: country),
                Expanded(
                  child: Text(
                    name,
                    style: text.bodyLarge?.copyWith(color: scheme.onSurface),
                  ),
                ),
                Text(
                  country.dialCode,
                  textDirection: TextDirection.ltr,
                  style: text.bodyLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                SizedBox.square(
                  dimension: DsSize.icon,
                  child: selected
                      ? DsIcon(DsIcons.check, color: scheme.primary)
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
