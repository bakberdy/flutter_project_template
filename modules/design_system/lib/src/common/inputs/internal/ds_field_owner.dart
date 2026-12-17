import 'package:material_ui/material_ui.dart';

/// Gives a field state the caller's controller and focus node, or its own
/// when the caller passes none, and rebuilds when the text changes (for the
/// clear button, the counter and the Figma `Value` Empty/Filled).
mixin DsFieldOwner<T extends StatefulWidget> on State<T> {
  TextEditingController? _ownController;
  FocusNode? _ownFocusNode;

  TextEditingController? get widgetController;
  FocusNode? get widgetFocusNode;

  TextEditingController get controller =>
      widgetController ?? (_ownController ??= TextEditingController());

  FocusNode get focusNode => widgetFocusNode ?? (_ownFocusNode ??= FocusNode());

  TextEditingController? _listened;

  @override
  void initState() {
    super.initState();
    _listen();
  }

  @override
  void didUpdateWidget(T oldWidget) {
    super.didUpdateWidget(oldWidget);
    _listen();
  }

  void _listen() {
    final current = controller;
    if (identical(current, _listened)) return;
    _listened?.removeListener(_onText);
    _listened = current..addListener(_onText);
  }

  void _onText() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _listened?.removeListener(_onText);
    _ownController?.dispose();
    _ownFocusNode?.dispose();
    super.dispose();
  }
}
