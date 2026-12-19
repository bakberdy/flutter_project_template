import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// The keyboard order of a form: wrap the fields of one form in it.
///
/// Every single-line field of the design system inside the scope that sets
/// no `textInputAction` of its own takes its keyboard action from here:
/// Next on each field but the last one on screen (top to bottom, then
/// start to end), Done on the last. Next moves the focus to the following
/// field; Done hides the keyboard and calls [onSubmit], so the keyboard
/// submits the form like its main button. A field's own `onSubmitted`
/// still runs. Fields that cannot take focus (disabled) are skipped.
///
/// After a failed submit, [DsFormScopeState.focusFirstError] moves the
/// focus to the first field that shows an error: the keyboard opens on it,
/// it scrolls into view, and a screen reader reads its name and error.
///
/// The scope is also an [AutofillGroup], so the platform fills related
/// fields (a name, an e-mail and a password) together, and saves them when
/// the form goes away.
class DsFormScope extends StatefulWidget {
  const DsFormScope({required this.child, this.onSubmit, super.key});

  final Widget child;

  /// What Done on the last field does after hiding the keyboard; usually
  /// what the form's main button does, and null while that button is
  /// disabled.
  final VoidCallback? onSubmit;

  /// The scope around [context], if any.
  static DsFormScopeState? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_DsFormScopeMarker>()?.state;

  @override
  State<DsFormScope> createState() => DsFormScopeState();
}

/// The fields a [DsFormScope] orders. Fields register their focus node
/// while they are built inside the scope; the order follows their place on
/// screen and is refreshed after each frame in which a field came or went.
class DsFormScopeState extends State<DsFormScope> {
  final _fields = <FocusNode>[];
  final _invalid = <FocusNode>{};
  final _order = ValueNotifier<List<FocusNode>>(const []);
  bool _refreshScheduled = false;

  /// The fields in keyboard order; listen to it to follow which one is last.
  ValueListenable<List<FocusNode>> get order => _order;

  void register(FocusNode field) {
    if (_fields.contains(field)) return;
    _fields.add(field);
    _scheduleRefresh();
  }

  void unregister(FocusNode field) {
    _invalid.remove(field);
    if (!_fields.remove(field)) return;
    _scheduleRefresh();
  }

  /// Records whether [field] shows an error now.
  void reportError(FocusNode field, {required bool invalid}) {
    if (invalid) {
      _invalid.add(field);
    } else {
      _invalid.remove(field);
    }
  }

  /// Focuses the first field in keyboard order that shows an error; false
  /// when none does. Call it after the frame that shows the errors.
  bool focusFirstError() {
    _refresh();
    for (final field in _order.value) {
      if (_invalid.contains(field) && _focusable(field)) {
        field.requestFocus();
        return true;
      }
    }
    return false;
  }

  /// Next for every field but the last one that can take focus; Done for
  /// that one (and for a field the scope does not know).
  TextInputAction actionFor(FocusNode field) {
    final fields = _order.value.where(_focusable).toList();
    if (fields.isEmpty || !fields.contains(field)) {
      return TextInputAction.done;
    }
    return identical(fields.last, field)
        ? TextInputAction.done
        : TextInputAction.next;
  }

  /// The keyboard action of [field]: focus the next field, or, from the
  /// last one, hide the keyboard and submit.
  void advance(FocusNode field) {
    _refresh();
    final fields = _order.value.where(_focusable).toList();
    final index = fields.indexOf(field);
    if (index >= 0 && index < fields.length - 1) {
      fields[index + 1].requestFocus();
      return;
    }
    field.unfocus();
    widget.onSubmit?.call();
  }

  static bool _focusable(FocusNode node) =>
      node.context != null && node.canRequestFocus && !node.skipTraversal;

  void _scheduleRefresh() {
    if (_refreshScheduled) return;
    _refreshScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshScheduled = false;
      if (mounted) _refresh();
    });
  }

  void _refresh() {
    final placed = _fields.where((node) => node.context != null).toList()
      ..sort(_compare);
    if (!listEquals(placed, _order.value)) _order.value = placed;
  }

  int _compare(FocusNode a, FocusNode b) {
    final first = a.rect;
    final second = b.rect;
    final rows = first.top.compareTo(second.top);
    if (rows != 0 && (first.top - second.top).abs() >= 1) return rows;
    final rtl = Directionality.maybeOf(context) == TextDirection.rtl;
    final columns = first.left.compareTo(second.left);
    return rtl ? -columns : columns;
  }

  @override
  void dispose() {
    _order.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _DsFormScopeMarker(
    state: this,
    child: AutofillGroup(child: widget.child),
  );
}

class _DsFormScopeMarker extends InheritedWidget {
  const _DsFormScopeMarker({required this.state, required super.child});

  final DsFormScopeState state;

  @override
  bool updateShouldNotify(_DsFormScopeMarker oldWidget) =>
      !identical(state, oldWidget.state);
}
