import 'package:client_auth/src/common/presentation/extensions/client_auth_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the country list of the phone field over the whole app; null
/// when it was closed without a choice.
Future<DsCountry?> pickAuthCountry(
  BuildContext context, {
  required DsCountry selected,
}) => DsBottomSheet.show<DsCountry>(
  context,
  useRootNavigator: true,
  builder: (sheetContext) => DsBottomSheet<DsCountry>(
    title: context.l10n.authCountryTitle,
    child: DsCountryList(
      selected: selected,
      onSelected: (country) => Navigator.of(sheetContext).pop(country),
    ),
  ),
);
