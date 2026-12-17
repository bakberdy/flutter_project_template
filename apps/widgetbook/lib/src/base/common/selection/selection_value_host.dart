import 'package:material_ui/material_ui.dart';

/// Holds the value of a selection use case so a tap changes it, starting
/// from [initialValue] (the Figma variant) and again whenever it changes.
class SelectionValueHost<T> extends StatefulWidget {
  const SelectionValueHost({
    required this.initialValue,
    required this.builder,
    super.key,
  });

  final T initialValue;
  final Widget Function(
    BuildContext context,
    T value,
    ValueChanged<T> onChanged,
  )
  builder;

  @override
  State<SelectionValueHost<T>> createState() => _SelectionValueHostState<T>();
}

class _SelectionValueHostState<T> extends State<SelectionValueHost<T>> {
  late T _value = widget.initialValue;

  @override
  void didUpdateWidget(SelectionValueHost<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Another use case or knob value: start from its variant.
    if (oldWidget.initialValue != widget.initialValue) {
      _value = widget.initialValue;
    }
  }

  void _onChanged(T value) => setState(() => _value = value);

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _value, _onChanged);
}
