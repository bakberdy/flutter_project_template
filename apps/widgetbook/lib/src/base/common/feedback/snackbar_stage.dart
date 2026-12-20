import 'dart:math' as math;

import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// A window of [width] with its own `Scaffold`, so a snackbar shows the
/// layout of that width. [onShow] runs once the stage is on screen, whenever
/// [inputs] change, and on the "show" button.
class SnackbarStage extends StatefulWidget {
  const SnackbarStage({
    required this.width,
    required this.showLabel,
    required this.onShow,
    required this.inputs,
    super.key,
  });

  static const double height = 360;

  final double width;
  final String showLabel;
  final void Function(BuildContext context) onShow;

  /// What [onShow] shows (for example a record of the knob values); the
  /// stage shows again only when it changes, not on every rebuild.
  final Object inputs;

  @override
  State<SnackbarStage> createState() => _SnackbarStageState();
}

class _SnackbarStageState extends State<SnackbarStage> {
  BuildContext? _scaffoldContext;

  @override
  void initState() {
    super.initState();
    _scheduleShow();
  }

  @override
  void didUpdateWidget(SnackbarStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.inputs != widget.inputs) _scheduleShow();
  }

  void _scheduleShow() =>
      WidgetsBinding.instance.addPostFrameCallback((_) => _show());

  void _show() {
    final context = _scaffoldContext;
    if (!mounted || context == null || !context.mounted) return;
    widget.onShow(context);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      // Never wider than the space the stage is given on a narrow phone.
      final width = constraints.hasBoundedWidth
          ? math.min(widget.width, constraints.maxWidth)
          : widget.width;
      return SizedBox(
        width: width,
        height: SnackbarStage.height,
        child: MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(size: Size(width, SnackbarStage.height)),
          child: Scaffold(
            body: Builder(
              builder: (context) {
                _scaffoldContext = context;
                return Center(
                  child: DsButton(
                    label: widget.showLabel,
                    onPressed: _show,
                    expand: false,
                  ),
                );
              },
            ),
          ),
        ),
      );
    },
  );
}
