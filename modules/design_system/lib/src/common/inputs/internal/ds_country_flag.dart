import 'package:design_system/src/common/inputs/phone/ds_country.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:material_ui/material_ui.dart';

/// The flag of [country] at icon size; decorative, the country is named
/// next to it.
class DsCountryFlag extends StatelessWidget {
  const DsCountryFlag({required this.country, this.opacity = 1, super.key});

  final DsCountry country;
  final double opacity;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: country.flag.image(
      width: DsSize.icon,
      height: DsSize.icon,
      opacity: AlwaysStoppedAnimation(opacity),
      errorBuilder: (context, error, stackTrace) =>
          const SizedBox.square(dimension: DsSize.icon),
    ),
  );
}
