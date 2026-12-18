import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Sets the status bar icons for a bar painted in [color] (light icons on a
/// dark bar), as Material's `AppBar` does, and paints [color] under a
/// Material surface so the state layers of the bar's buttons show.
class DsSystemBarStyle extends StatelessWidget {
  const DsSystemBarStyle({
    required this.color,
    required this.child,
    super.key,
  });

  final Color color;
  final Widget child;

  /// `Semantics.namesRoute` for an app-bar title, as Material's `AppBar`:
  /// the title names the route except on Apple platforms, whose screen
  /// readers name routes another way.
  static bool? get namesRoute => switch (defaultTargetPlatform) {
    TargetPlatform.iOS || TargetPlatform.macOS => null,
    _ => true,
  };

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: ThemeData.estimateBrightnessForColor(color) == Brightness.dark
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark,
    child: Material(color: color, child: child),
  );
}
