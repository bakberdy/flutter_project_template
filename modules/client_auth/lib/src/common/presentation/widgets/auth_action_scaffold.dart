import 'package:client_auth/src/common/presentation/widgets/auth_bottom_action.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// An auth page with one primary [action]: the [appBar], the scrolling
/// [content] at a form's readable width (`DsContentWidth.form`) and the
/// action.
///
/// The action sits in the bottom bar ([AuthBottomAction]), so a Snackbar
/// about it floats above it, and it rides above the keyboard. In a short
/// window (a phone in landscape) with the keyboard closed it moves to the
/// end of the scrolling content instead, so the content keeps the height.
class AuthActionScaffold extends StatelessWidget {
  const AuthActionScaffold({
    required this.appBar,
    required this.content,
    required this.action,
    this.padding = const EdgeInsets.all(DsSpacing.spacing16),
    this.bottomGap = DsSpacing.spacing16,
    super.key,
  });

  final PreferredSizeWidget appBar;
  final Widget content;
  final Widget action;

  /// Around [content] inside the scroll view.
  final EdgeInsetsGeometry padding;

  /// The gap under the action in the bottom bar while the keyboard is
  /// closed.
  final double bottomGap;

  static const _contentKey = ValueKey('content');

  @override
  Widget build(BuildContext context) {
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final inline = context.dsWindowSize.short && !keyboardOpen;
    return Scaffold(
      appBar: appBar,
      bottomNavigationBar: inline
          ? null
          : AuthBottomAction(bottomGap: bottomGap, child: action),
      body: SafeArea(
        bottom: inline,
        child: SingleChildScrollView(
          padding: padding,
          child: DsContentWidth.form(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                KeyedSubtree(key: _contentKey, child: content),
                if (inline)
                  Padding(
                    padding: const EdgeInsets.only(top: DsSpacing.spacing24),
                    child: action,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
