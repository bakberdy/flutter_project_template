import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../pickers/picker_harness.dart';

/// Holds a field's value so a change shows; records every change. [value]
/// replaces the held value from outside (for example while a list is open).
class SelectionHost<V> extends StatefulWidget {
  const SelectionHost({
    required this.initial,
    required this.changes,
    required this.builder,
    this.value,
    super.key,
  });

  final V initial;
  final List<V> changes;
  final ValueNotifier<V>? value;
  final Widget Function(V value, ValueChanged<V> onChanged) builder;

  @override
  State<SelectionHost<V>> createState() => _SelectionHostState<V>();
}

class _SelectionHostState<V> extends State<SelectionHost<V>> {
  late V _value = widget.initial;

  @override
  void initState() {
    super.initState();
    widget.value?.addListener(_external);
  }

  @override
  void dispose() {
    widget.value?.removeListener(_external);
    super.dispose();
  }

  void _external() {
    final value = widget.value;
    if (value != null) setState(() => _value = value.value);
  }

  @override
  Widget build(BuildContext context) => widget.builder(_value, (value) {
    widget.changes.add(value);
    setState(() => _value = value);
  });
}

/// Pumps [child] with 16 padding at the top of a [width]-wide app.
Future<void> pumpSelection(
  WidgetTester tester,
  Widget child, {
  double width = 390,
  Locale locale = const Locale('en'),
  TextDirection? textDirection,
}) => pumpPickerApp(
  tester,
  width: width,
  locale: locale,
  textDirection: textDirection,
  child: Padding(
    key: UniqueKey(),
    padding: const EdgeInsets.all(16),
    child: child,
  ),
);

/// The text of the only editable field.
String fieldText(WidgetTester tester) =>
    tester.widget<EditableText>(find.byType(EditableText)).controller.text;
