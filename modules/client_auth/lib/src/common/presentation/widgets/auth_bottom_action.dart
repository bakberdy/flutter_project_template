import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The primary action of an auth page, for `Scaffold.bottomNavigationBar`.
///
/// It keeps the bottom safe area and [bottomGap] under the [child]. While the
/// keyboard is open it sits right above it, so a person who typed a value
/// goes on without closing the keyboard.
class AuthBottomAction extends StatelessWidget {
  const AuthBottomAction({
    required this.child,
    this.bottomGap = DsSpacing.spacing16,
    super.key,
  });

  final Widget child;

  /// The gap under the action while the keyboard is closed.
  final double bottomGap;

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final open = keyboard > 0;
    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: SafeArea(
        top: false,
        // The keyboard covers the safe area.
        bottom: !open,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            DsSpacing.spacing16,
            open ? DsSpacing.spacing8 : 0,
            DsSpacing.spacing16,
            open ? DsSpacing.spacing8 : bottomGap,
          ),
          child: child,
        ),
      ),
    );
  }
}
