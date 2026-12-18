import 'package:design_system/src/common/inputs/ds_field_availability.dart';
import 'package:design_system/src/common/selection/internal/ds_radio_indicator.dart';
import 'package:design_system/src/common/selection/internal/ds_radio_scope.dart';
import 'package:design_system/src/common/selection/internal/ds_selection_control.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/Radio`: one choice of a mutually exclusive group. It must sit
/// below a `DsRadioGroup<T>` of the same type, which holds the selected
/// value, the keyboard navigation and the group's one Tab stop.
///
/// The radio is selected while [value] equals the group value. A tap,
/// Space or Enter on an unselected radio selects it; a selected radio does
/// not unselect. With a [label] the row fills its parent and is the tap
/// target; without one the control is 48 × 48 and [semanticLabel] names it.
class DsRadio<T> extends StatefulWidget {
  const DsRadio({
    required this.value,
    this.availability = DsFieldAvailability.enabled,
    this.label,
    this.description,
    this.semanticLabel,
    super.key,
  }) : assert(
         (label ?? semanticLabel ?? '') != '',
         'A radio needs a label or a semanticLabel',
       ),
       assert(
         description == null || label != null,
         'A description needs a label',
       );

  /// The value this radio stands for.
  final T value;

  /// Figma `Availability`.
  final DsFieldAvailability availability;

  /// Figma `Label`; null hides the `Label Block`.
  final String? label;

  /// Figma `Description`; null is `Show Description=false`.
  final String? description;

  /// Accessible name when there is no [label].
  final String? semanticLabel;

  @override
  State<DsRadio<T>> createState() => _DsRadioState<T>();
}

class _DsRadioState<T> extends State<DsRadio<T>> implements DsRadioMember<T> {
  @override
  final FocusNode focusNode = FocusNode(debugLabel: 'DsRadio');

  DsRadioScope<T>? _scope;

  @override
  T get value => widget.value;

  @override
  DsFieldAvailability get availability => widget.availability;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scope = DsRadioScope.maybeOf<T>(context);
    assert(
      scope != null,
      'DsRadio<$T> must be placed below a DsRadioGroup<$T>',
    );
    if (scope?.members != _scope?.members) _scope?.unregister(this);
    _scope = scope?..register(this);
  }

  @override
  void dispose() {
    _scope?.unregister(this);
    focusNode.dispose();
    super.dispose();
  }

  void _move({required bool forward}) => _scope?.move(this, forward: forward);

  @override
  Widget build(BuildContext context) {
    final scope = DsRadioScope.maybeOf<T>(context);
    if (scope == null) {
      throw FlutterError(
        'DsRadio<$T> must be placed below a DsRadioGroup<$T>.',
      );
    }
    final scheme = context.dsColors;
    final selected = widget.value == scope.groupValue;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return DsSelectionControl(
      availability: widget.availability,
      onActivate: selected ? null : () => scope.onChanged(widget.value),
      indicator: DsRadioIndicator(selected: selected),
      ringShape: DsShape.shapeFull,
      // Figma `Shared/Radio` Focused variants: the ring is `On Surface`
      // around the selected (Primary) radio and `Primary` around the
      // unselected one, so the ring never matches the indicator's color.
      ringColor: selected ? scheme.onSurface : scheme.primary,
      targetSize: const Size.square(DsSize.touchTargetMobile),
      label: widget.label,
      description: widget.description,
      semanticLabel: widget.semanticLabel,
      checked: selected,
      inMutuallyExclusiveGroup: true,
      focusNode: focusNode,
      skipTraversal: scope.tabStop != this,
      shortcuts: {
        const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
            _move(forward: true),
        const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
            _move(forward: false),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
            _move(forward: !rtl),
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
            _move(forward: rtl),
      },
    );
  }
}
