import 'package:flutter/widgets.dart';

/// Calls [onReturn] each time [child] is on screen again after it was out of
/// sight: its tab was selected again, or the page that covered it was left.
/// What it shows may have changed meanwhile and is read again (BRQ-10 S1,
/// AC9). The first appearance is not reported.
///
/// It follows [TickerMode], which the navigator turns off under an opaque
/// page and the main tabs turn off while another one is active.
class ScreenReturnListener extends StatefulWidget {
  const ScreenReturnListener({
    required this.onReturn,
    required this.child,
    super.key,
  });

  final void Function(BuildContext context) onReturn;
  final Widget child;

  @override
  State<ScreenReturnListener> createState() => _ScreenReturnListenerState();
}

class _ScreenReturnListenerState extends State<ScreenReturnListener> {
  bool? _visible;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final visible = TickerMode.valuesOf(context).enabled;
    final returned = visible && _visible == false;
    _visible = visible;
    // After the frame: the callback may change state above this widget.
    if (returned) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onReturn(context);
      });
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
