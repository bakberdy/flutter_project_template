import 'package:design_system/src/foundation/icons/ds_icons.dart';

/// Figma property `Tone` of the Alert types of `Mobile/BottomSheet` and
/// `Desktop/Dialog`: the status icon of the 64 dp `Icon Badge` and its
/// colour (`Brand`, `Primary`, `Tertiary`, `Error`, tint at 12 %).
enum DsOverlayTone {
  info(DsIcons.info),
  success(DsIcons.statusSuccess),
  warning(DsIcons.warning),
  error(DsIcons.statusError);

  const DsOverlayTone(this.icon);

  /// The Figma `Status Icon` of the tone.
  final DsIcons icon;
}
