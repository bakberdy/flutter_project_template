import 'package:design_system/src/common/selection/internal/ds_radio_scope.dart';
import 'package:material_ui/material_ui.dart';

/// The mutually exclusive group of `DsRadio`s below it: holds the
/// selected [groupValue] and reports changes through [onChanged].
///
/// The group is one Tab stop (the selected radio, otherwise the first
/// enabled one). While a radio of the group has focus, the arrow keys move
/// focus and selection to the next or previous enabled radio of this group
/// only, wrapping at the ends; Left and Right are mirrored in RTL. Screen
/// readers announce the group with [semanticLabel].
class DsRadioGroup<T> extends StatefulWidget {
  const DsRadioGroup({
    required this.groupValue,
    required this.onChanged,
    required this.child,
    this.semanticLabel,
    super.key,
  });

  /// The selected value; null selects none.
  final T? groupValue;

  final ValueChanged<T> onChanged;

  /// Accessible name of the group, for example the question it answers.
  final String? semanticLabel;

  /// The layout holding the radios.
  final Widget child;

  @override
  State<DsRadioGroup<T>> createState() => _DsRadioGroupState<T>();
}

class _DsRadioGroupState<T> extends State<DsRadioGroup<T>> {
  final List<DsRadioMember<T>> _members = [];
  int _revision = 0;
  bool _refreshScheduled = false;

  /// After radios join or leave, the Tab stop can move: once the frame is
  /// done, set every radio's traversal at once and rebuild them so their
  /// widgets agree.
  void _onMembersChanged() {
    if (_refreshScheduled) return;
    _refreshScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshScheduled = false;
      if (!mounted) return;
      final tabStop = DsRadioScope.tabStopOf(_members, widget.groupValue);
      for (final member in _members) {
        member.focusNode.skipTraversal = member != tabStop;
      }
      setState(() => _revision++);
    });
  }

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    label: widget.semanticLabel,
    child: DsRadioScope<T>(
      groupValue: widget.groupValue,
      onChanged: widget.onChanged,
      members: _members,
      onMembersChanged: _onMembersChanged,
      revision: _revision,
      child: widget.child,
    ),
  );
}
