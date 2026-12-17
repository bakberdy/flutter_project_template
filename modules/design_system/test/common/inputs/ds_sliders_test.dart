import 'dart:ui'
    show SemanticsAction, SemanticsFlag, SemanticsValidationResult, Tristate;

import 'package:design_system/design_system.dart';
import 'package:design_system/src/common/inputs/internal/ds_field_control.dart';
import 'package:design_system/src/common/inputs/internal/ds_slider_scale.dart';
import 'package:design_system/src/common/inputs/internal/ds_slider_track.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/package_assets.dart';
import 'support/input_harness.dart';

String _format(double value) => '${value.round()}';

/// A [DsSlider] that keeps its value and records the callbacks.
class _SliderHost extends StatefulWidget {
  const _SliderHost({
    super.key,
    this.log,
    this.values,
    this.initial = 50,
    this.max = 100,
    this.divisions,
    this.clampTo,
    this.availability = DsFieldAvailability.enabled,
    this.focusNode,
  });

  final List<String>? log;

  /// Every value [DsSlider.onChanged] reports, unformatted.
  final List<double>? values;
  final double initial;
  final double max;
  final int? divisions;

  /// The host keeps at most this value (a parent that clamps).
  final double? clampTo;
  final DsFieldAvailability availability;
  final FocusNode? focusNode;

  @override
  State<_SliderHost> createState() => _SliderHostState();
}

class _SliderHostState extends State<_SliderHost> {
  late double value = widget.initial;
  late DsFieldAvailability availability = widget.availability;

  void disable() => setState(() => availability = DsFieldAvailability.disabled);

  @override
  Widget build(BuildContext context) => DsSlider(
    label: 'Distance',
    value: value,
    max: widget.max,
    divisions: widget.divisions,
    formatValue: _format,
    helperText: 'From 0 to 100',
    availability: availability,
    focusNode: widget.focusNode,
    onChangeStart: (v) => widget.log?.add('start ${_format(v)}'),
    onChangeEnd: (v) => widget.log?.add('end ${_format(v)}'),
    onChanged: (v) {
      widget.values?.add(v);
      final clampTo = widget.clampTo;
      setState(() => value = clampTo != null && v > clampTo ? clampTo : v);
    },
  );
}

/// A [DsRangeSlider] that keeps its values and records the callbacks.
class _RangeHost extends StatefulWidget {
  const _RangeHost({
    required this.initial,
    this.focusNode,
    this.log,
    this.availability = DsFieldAvailability.enabled,
  });

  final RangeValues initial;
  final FocusNode? focusNode;
  final List<String>? log;
  final DsFieldAvailability availability;

  @override
  State<_RangeHost> createState() => _RangeHostState();
}

class _RangeHostState extends State<_RangeHost> {
  late RangeValues values = widget.initial;

  String _pair(RangeValues v) => '${_format(v.start)}-${_format(v.end)}';

  @override
  Widget build(BuildContext context) => DsRangeSlider(
    label: 'Price',
    values: values,
    max: 100,
    divisions: 100,
    formatValue: _format,
    focusNode: widget.focusNode,
    availability: widget.availability,
    onChangeStart: (v) => widget.log?.add('start ${_pair(v)}'),
    onChangeEnd: (v) => widget.log?.add('end ${_pair(v)}'),
    onChanged: (v) {
      widget.log?.add('changed ${_pair(v)}');
      setState(() => values = v);
    },
  );
}

/// A [DsRangeField] that keeps its value and records each change.
class _FieldHost extends StatefulWidget {
  const _FieldHost({
    super.key,
    this.log,
    this.initial = const DsNumberRange(start: 18, end: 35),
    this.min = 18,
    this.max = 99,
    this.errorText,
    this.reject = false,
    this.availability = DsFieldAvailability.enabled,
  });

  final List<DsNumberRange>? log;
  final DsNumberRange initial;
  final int min;
  final int max;
  final String? errorText;

  /// The host rebuilds on a change but keeps its value (a parent that
  /// rejects the change).
  final bool reject;
  final DsFieldAvailability availability;

  @override
  State<_FieldHost> createState() => _FieldHostState();
}

class _FieldHostState extends State<_FieldHost> {
  late DsNumberRange value = widget.initial;

  void set(DsNumberRange next) => setState(() => value = next);

  @override
  Widget build(BuildContext context) => DsRangeField(
    label: 'Participant age',
    startLabel: 'From',
    endLabel: 'To',
    min: widget.min,
    max: widget.max,
    value: value,
    helperText: 'Inclusive',
    errorText: widget.errorText,
    availability: widget.availability,
    onChanged: (v) {
      widget.log?.add(v);
      setState(() {
        if (!widget.reject) value = v;
      });
    },
  );
}

final Finder _track = find.byType(DsSliderTrack);
final Finder _thumbs = find.descendant(
  of: _track,
  matching: find.byType(AnimatedContainer),
);

/// The point on the track at [fraction] (0 = left end of the track).
Offset _at(WidgetTester tester, double fraction, {Finder? track}) {
  final rect = tester.getRect(track ?? _track.first);
  const inset = DsSize.touchTargetMobile / 2;
  return Offset(
    rect.left + inset + fraction * (rect.width - 2 * inset),
    rect.center.dy,
  );
}

double _thumbX(WidgetTester tester, [int index = 0]) =>
    tester.getCenter(_thumbs.at(index)).dx;

double _thumbSize(WidgetTester tester, [int index = 0]) =>
    tester.getSize(_thumbs.at(index)).width;

ShapeDecoration _thumbDecoration(WidgetTester tester, [int index = 0]) {
  final decoration = tester
      .widget<AnimatedContainer>(_thumbs.at(index))
      .decoration;
  if (decoration is! ShapeDecoration) {
    throw TestFailure('Thumb $index has no ShapeDecoration: $decoration');
  }
  return decoration;
}

Matcher _near(double value) => moreOrLessEquals(value, epsilon: 0.01);

void main() {
  usePackageAssets();

  group('DsSlider', () {
    testWidgets('lays out label, value, 48 dp track and helper per Figma', (
      tester,
    ) async {
      await pumpField(tester, const _SliderHost());
      final scheme = schemeIn(tester);

      final label = tester.widget<Text>(find.text('Distance'));
      expect(label.style?.color, scheme.onSurfaceVariant);
      expect(
        label.style?.fontSize,
        DsTheme.light().textTheme.labelMedium?.fontSize,
      );
      expect(
        tester.widget<Text>(find.text('50')).style?.color,
        scheme.onSurface,
      );
      expect(
        tester.widget<Text>(find.text('From 0 to 100')).style?.color,
        scheme.onSurfaceVariant,
      );
      expect(tester.getSize(_track).height, DsSize.touchTargetMobile);
      expect(
        tester.getTopLeft(find.text('50')).dy -
            tester.getBottomLeft(find.text('Distance')).dy,
        DsSpacing.spacing8,
      );
      expect(_thumbX(tester), _near(_at(tester, 0.5).dx));
      expect(_thumbSize(tester), DsSize.sliderThumb);
      expect(_thumbDecoration(tester).color, scheme.primary);
    });

    testWidgets('a drag moves the thumb, reports start / end, grows it', (
      tester,
    ) async {
      final log = <String>[];
      await pumpField(tester, _SliderHost(log: log));

      final gesture = await tester.startGesture(_at(tester, 0.5));
      await gesture.moveBy(const Offset(20, 0));
      await gesture.moveTo(_at(tester, 0.75));
      await tester.pumpAndSettle();
      expect(_thumbSize(tester), DsSize.sliderThumbPressed);
      await gesture.up();
      await tester.pumpAndSettle();

      expect(find.text('75'), findsOneWidget);
      expect(log.first, 'start 50');
      expect(log.last, 'end 75');
      expect(_thumbSize(tester), DsSize.sliderThumb);
    });

    testWidgets('a tap on the track moves the thumb there', (tester) async {
      final log = <String>[];
      await pumpField(tester, _SliderHost(log: log));
      await tester.tapAt(_at(tester, 0.25));
      await tester.pumpAndSettle();
      expect(find.text('25'), findsOneWidget);
      expect(log, ['start 50', 'end 25']);
    });

    testWidgets('divisions snap the value to the nearest step', (
      tester,
    ) async {
      await pumpField(tester, const _SliderHost(divisions: 4));
      await tester.tapAt(_at(tester, 0.6));
      await tester.pumpAndSettle();
      expect(find.text('50'), findsOneWidget);
      await tester.tapAt(_at(tester, 0.9));
      await tester.pumpAndSettle();
      expect(find.text('100'), findsOneWidget);
    });

    testWidgets('keys: arrows, Page Up / Down, Home / End', (tester) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await pumpField(tester, _SliderHost(focusNode: focus));
      focus.requestFocus();
      await tester.pump();

      Future<void> key(LogicalKeyboardKey key, String expected) async {
        await tester.sendKeyEvent(key);
        await tester.pump();
        expect(find.text(expected), findsOneWidget, reason: '$key');
      }

      await key(LogicalKeyboardKey.arrowRight, '51');
      await key(LogicalKeyboardKey.arrowUp, '52');
      await key(LogicalKeyboardKey.arrowLeft, '51');
      await key(LogicalKeyboardKey.arrowDown, '50');
      await key(LogicalKeyboardKey.pageUp, '60');
      await key(LogicalKeyboardKey.pageDown, '50');
      await key(LogicalKeyboardKey.end, '100');
      await key(LogicalKeyboardKey.arrowRight, '100');
      await key(LogicalKeyboardKey.home, '0');
      await key(LogicalKeyboardKey.arrowLeft, '0');
    });

    testWidgets('keys step by one division when stepped', (tester) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await pumpField(
        tester,
        _SliderHost(divisions: 4, focusNode: focus),
      );
      focus.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(find.text('75'), findsOneWidget);
    });

    testWidgets('RTL: min is on the right and → decreases', (tester) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await pumpField(
        tester,
        Directionality(
          textDirection: TextDirection.rtl,
          child: _SliderHost(initial: 20, focusNode: focus),
        ),
      );
      expect(_thumbX(tester), _near(_at(tester, 0.8).dx));

      await tester.tapAt(_at(tester, 0.9));
      await tester.pumpAndSettle();
      expect(find.text('10'), findsOneWidget);

      focus.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(find.text('9'), findsOneWidget);
    });

    testWidgets('semantics: an adjustable slider with the formatted value', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpField(tester, const _SliderHost());

      final data = tester
          .getSemantics(find.bySemanticsLabel('Distance'))
          .getSemanticsData();
      expect(data.flagsCollection.isSlider, isTrue);
      expect(data.value, '50');
      expect(data.increasedValue, '51');
      expect(data.decreasedValue, '49');
      expect(data.hint, 'From 0 to 100');
      expect(data.hasAction(SemanticsAction.increase), isTrue);

      tester.semantics.performAction(
        find.semantics.byLabel('Distance'),
        SemanticsAction.increase,
      );
      await tester.pump();
      expect(find.text('51'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('disabled: 38 %, no input, no actions, not focusable', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await pumpField(
        tester,
        _SliderHost(
          availability: DsFieldAvailability.disabled,
          focusNode: focus,
        ),
      );
      expect(
        tester
            .widget<Opacity>(
              find.ancestor(of: _track, matching: find.byType(Opacity)).first,
            )
            .opacity,
        DsState.disabledContent,
      );
      await tester.tapAt(_at(tester, 0.9));
      await tester.pumpAndSettle();
      expect(find.text('50'), findsOneWidget);

      focus.requestFocus();
      await tester.pump();
      expect(focus.hasFocus, isFalse);

      final data = tester
          .getSemantics(find.bySemanticsLabel('Distance'))
          .getSemanticsData();
      expect(data.hasAction(SemanticsAction.increase), isFalse);
      expect(data.flagsCollection.isEnabled, Tristate.isFalse);
      handle.dispose();
    });

    testWidgets('read-only: focusable, keys and taps change nothing', (
      tester,
    ) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await pumpField(
        tester,
        _SliderHost(
          availability: DsFieldAvailability.readOnly,
          focusNode: focus,
        ),
      );
      focus.requestFocus();
      await tester.pump();
      expect(focus.hasFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.tapAt(_at(tester, 0.9));
      await tester.pumpAndSettle();
      expect(find.text('50'), findsOneWidget);
    });

    testWidgets('keyboard focus draws the 2 dp Outline stroke on the thumb', (
      tester,
    ) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await pumpField(tester, _SliderHost(focusNode: focus));
      expect(
        (_thumbDecoration(tester).shape as CircleBorder).side,
        BorderSide.none,
      );
      focus.requestFocus();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      final side = (_thumbDecoration(tester).shape as CircleBorder).side;
      expect(side.color, schemeIn(tester).outline);
      expect(side.width, DsFocus.width);
    });

    testWidgets('reduced motion resizes the thumb without animation', (
      tester,
    ) async {
      await pumpField(
        tester,
        const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: _SliderHost(),
        ),
      );
      expect(
        tester.widget<AnimatedContainer>(_thumbs).duration,
        Duration.zero,
      );
      await pumpField(tester, const _SliderHost());
      expect(
        tester.widget<AnimatedContainer>(_thumbs).duration,
        DsMotion.durationPressed,
      );
    });
  });

  group('DsRangeSlider', () {
    testWidgets('shows both values and names its thumbs', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpField(
        tester,
        const _RangeHost(initial: RangeValues(20, 80)),
      );
      expect(find.text('20–80'), findsOneWidget);
      final start = tester
          .getSemantics(find.bySemanticsLabel('Price, minimum'))
          .getSemanticsData();
      final end = tester
          .getSemantics(find.bySemanticsLabel('Price, maximum'))
          .getSemanticsData();
      expect(start.value, '20');
      expect(end.value, '80');
      expect(start.flagsCollection.isSlider, isTrue);
      expect(_thumbX(tester), _near(_at(tester, 0.2).dx));
      expect(_thumbX(tester, 1), _near(_at(tester, 0.8).dx));
      handle.dispose();
    });

    testWidgets('a dragged thumb stops at the other one', (tester) async {
      await pumpField(
        tester,
        const _RangeHost(initial: RangeValues(20, 60)),
      );
      final gesture = await tester.startGesture(_at(tester, 0.2));
      await gesture.moveBy(const Offset(20, 0));
      await gesture.moveTo(_at(tester, 0.9));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.text('60–60'), findsOneWidget);
    });

    testWidgets('equal thumbs: the drag direction picks the thumb', (
      tester,
    ) async {
      await pumpField(
        tester,
        const _RangeHost(initial: RangeValues(50, 50)),
      );
      var gesture = await tester.startGesture(_at(tester, 0.5));
      await gesture.moveBy(const Offset(20, 0));
      await gesture.moveTo(_at(tester, 0.7));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.text('50–70'), findsOneWidget);

      gesture = await tester.startGesture(_at(tester, 0.5));
      await gesture.moveBy(const Offset(-20, 0));
      await gesture.moveTo(_at(tester, 0.3));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.text('30–70'), findsOneWidget);
    });

    testWidgets('each thumb is a focus stop; Home / End stop at the other', (
      tester,
    ) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await pumpField(
        tester,
        _RangeHost(initial: const RangeValues(20, 80), focusNode: focus),
      );
      focus.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pump();
      expect(find.text('80–80'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.pump();
      expect(find.text('0–80'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.pump();
      expect(find.text('0–0'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pump();
      expect(find.text('0–100'), findsOneWidget);
    });
  });

  group('DsRangeField', () {
    final inputs = find.byType(EditableText);

    testWidgets('lays out label, two equal inputs, preview and helper', (
      tester,
    ) async {
      await pumpField(tester, const _FieldHost());
      final scheme = schemeIn(tester);
      expect(
        tester.widget<Text>(find.text('Participant age')).style?.color,
        scheme.onSurfaceVariant,
      );
      expect(find.text('From'), findsOneWidget);
      expect(find.text('To'), findsOneWidget);
      expect(find.text('Inclusive'), findsOneWidget);
      final controls = find.byType(DsFieldControl);
      expect(controls, findsNWidgets(2));
      expect(
        tester.getSize(controls.at(0)).width,
        tester.getSize(controls.at(1)).width,
      );
      expect(
        tester.getTopLeft(controls.at(1)).dx -
            tester.getTopRight(controls.at(0)).dx,
        DsSpacing.spacing16,
      );
      expect(tester.getSize(controls.at(0)).height, DsSize.textFieldCompact);
      // Preview: thumbs at 18 and 35 on 18…99, Surface ring.
      expect(_thumbX(tester), _near(_at(tester, 0).dx));
      expect(
        _thumbX(tester, 1),
        _near(_at(tester, 17 / 81).dx),
      );
      final side = (_thumbDecoration(tester).shape as CircleBorder).side;
      expect(side.color, scheme.surface);
      expect(side.width, DsSize.sliderPreviewThumbStroke);
    });

    testWidgets('typed limits are read on blur and Enter', (tester) async {
      final log = <DsNumberRange>[];
      await pumpField(tester, _FieldHost(log: log));
      await tester.enterText(inputs.at(0), '20');
      expect(log, isEmpty);
      await tester.enterText(inputs.at(1), '30');
      expect(log, [const DsNumberRange(start: 20, end: 35)]);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(log.last, const DsNumberRange(start: 20, end: 30));
      expect(_thumbX(tester), _near(_at(tester, 2 / 81).dx));
    });

    testWidgets('min above max: error under the field, both ringed, kept', (
      tester,
    ) async {
      final log = <DsNumberRange>[];
      await pumpField(tester, _FieldHost(log: log));
      await tester.enterText(inputs.at(0), '40');
      await tester.enterText(inputs.at(1), '20');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();

      expect(log.last, const DsNumberRange(start: 40, end: 20));
      expect(
        find.text('The minimum must not be greater than the maximum'),
        findsOneWidget,
      );
      expect(find.text('Inclusive'), findsNothing);
      expect(find.text('40'), findsOneWidget);
      expect(find.text('20'), findsOneWidget);
      final error = schemeIn(tester).error;
      for (final index in [0, 1]) {
        final box = tester.widget<DecoratedBox>(
          find
              .descendant(
                of: find.byType(DsFieldControl).at(index),
                matching: find.byType(DecoratedBox),
              )
              .first,
        );
        expect(
          ((box.decoration as ShapeDecoration).shape as RoundedRectangleBorder)
              .side
              .color,
          error,
        );
      }
      expect(
        inputSemantics(tester, inputs.at(0)).validationResult,
        SemanticsValidationResult.invalid,
      );
    });

    testWidgets('a limit outside the domain rings only that input', (
      tester,
    ) async {
      await pumpField(tester, const _FieldHost());
      await tester.enterText(inputs.at(0), '10');
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pump();
      expect(find.text('Enter a value from 18 to 99'), findsOneWidget);
      expect(
        inputSemantics(tester, inputs.at(0)).validationResult,
        SemanticsValidationResult.invalid,
      );
      expect(
        inputSemantics(tester, inputs.at(1)).validationResult,
        SemanticsValidationResult.none,
      );
    });

    testWidgets("the caller's error wins", (tester) async {
      await pumpField(
        tester,
        const _FieldHost(
          initial: DsNumberRange(start: 40, end: 20),
          errorText: 'Check the ages',
        ),
      );
      expect(find.text('Check the ages'), findsOneWidget);
      expect(
        find.text('The minimum must not be greater than the maximum'),
        findsNothing,
      );
    });

    testWidgets('an empty limit is null and sits at the domain edge', (
      tester,
    ) async {
      final log = <DsNumberRange>[];
      await pumpField(tester, _FieldHost(log: log));
      await tester.enterText(inputs.at(1), '');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(log.last, const DsNumberRange(start: 18));
      expect(find.text('Inclusive'), findsOneWidget);
      expect(_thumbX(tester, 1), _near(_at(tester, 1).dx));
    });

    testWidgets('dragging the preview writes the input', (tester) async {
      final log = <DsNumberRange>[];
      await pumpField(tester, _FieldHost(log: log));
      final gesture = await tester.startGesture(_at(tester, 17 / 81));
      await gesture.moveBy(const Offset(20, 0));
      await gesture.moveTo(_at(tester, 42 / 81));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.text('60'), findsOneWidget);
      expect(log.last, const DsNumberRange(start: 18, end: 60));
    });

    testWidgets('disabled and read-only keep the limits', (tester) async {
      final log = <DsNumberRange>[];
      await pumpField(
        tester,
        _FieldHost(log: log, availability: DsFieldAvailability.disabled),
      );
      expect(
        tester.widget<TextField>(find.byType(TextField).first).enabled,
        isFalse,
      );
      await tester.tapAt(_at(tester, 0.9));
      await tester.pumpAndSettle();

      await pumpField(
        tester,
        _FieldHost(log: log, availability: DsFieldAvailability.readOnly),
      );
      expect(
        tester.widget<TextField>(find.byType(TextField).first).readOnly,
        isTrue,
      );
      await tester.tapAt(_at(tester, 0.9));
      await tester.pumpAndSettle();
      expect(log, isEmpty);
    });

    testWidgets('the preview is pointer-only', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpField(tester, const _FieldHost());
      expect(find.semantics.byFlag(SemanticsFlag.isSlider), findsNothing);
      expect(
        tester.getSemantics(inputs.at(0)).getSemanticsData().label,
        'Participant age, From',
      );
      handle.dispose();
    });
  });

  group('DsSliderScale', () {
    test('a non-zero min: snapping, stepping and fractions', () {
      const scale = DsSliderScale(min: 10, max: 20, divisions: 5);
      expect(scale.step, 2);
      expect(scale.snap(13.2), 14);
      expect(scale.stepFrom(14, 1), 16);
      expect(scale.stepFrom(13, 1), 14);
      expect(scale.stepFrom(13, -1), 12);
      expect(scale.fractionOf(15), 0.5);
      expect(scale.valueAt(0.5), 16);
    });

    test('the page step never exceeds the range', () {
      const coarse = DsSliderScale(min: 0, max: 100, divisions: 4);
      expect(coarse.pageStepCount, 4);
      expect(coarse.pageStep, 100);
      const fine = DsSliderScale(min: 0, max: 1);
      expect(fine.pageStepCount, 10);
      expect(fine.pageStep, moreOrLessEquals(0.1));
    });

    test('values outside the scale are clamped', () {
      const scale = DsSliderScale(min: 0, max: 10, divisions: 10);
      expect(scale.snap(-5), 0);
      expect(scale.snap(50), 10);
      expect(scale.fractionOf(-1), 0);
      expect(scale.fractionOf(11), 1);
      expect(scale.stepFrom(50, 1), 10);
      expect(scale.stepFrom(-50, -1), 0);
    });

    test('continuous steps land on the 1 % grid without drift', () {
      const scale = DsSliderScale(min: 0, max: 1);
      var value = 0.0;
      for (var i = 0; i < 3; i++) {
        value = scale.stepFrom(value, 1);
      }
      expect(value, 0.03);
    });
  });

  group('DsNumberRange', () {
    test('checks bounds and order with the field rules', () {
      const valid = DsNumberRange(start: 18, end: 35);
      expect(valid.isValidWithin(18, 99), isTrue);
      expect(const DsNumberRange().isValidWithin(18, 99), isTrue);
      expect(const DsNumberRange(start: 40).isValidWithin(18, 99), isTrue);
      final reversed = const DsNumberRange(
        start: 40,
        end: 20,
      ).checkWithin(18, 99);
      expect(reversed.reversed, isTrue);
      expect(reversed.startOutside || reversed.endOutside, isFalse);
      final outside = const DsNumberRange(
        start: 10,
        end: 120,
      ).checkWithin(18, 99);
      expect(outside.startOutside, isTrue);
      expect(outside.endOutside, isTrue);
      expect(
        const DsNumberRange(start: 10).isValidWithin(18, 99),
        isFalse,
      );
    });

    test('has value equality', () {
      expect(
        const DsNumberRange(start: 1, end: 2),
        const DsNumberRange(start: 1, end: 2),
      );
      expect(
        const DsNumberRange(start: 1),
        isNot(const DsNumberRange(end: 1)),
      );
    });
  });

  group('DsSlider review fixes', () {
    testWidgets('supports intrinsic sizing', (tester) async {
      await pumpField(tester, const IntrinsicHeight(child: _SliderHost()));
      expect(tester.takeException(), isNull);
      expect(tester.getSize(_track).height, DsSize.touchTargetMobile);
    });

    testWidgets('draws the value a clamping parent keeps, also mid-drag', (
      tester,
    ) async {
      await pumpField(tester, const _SliderHost(clampTo: 60));
      final gesture = await tester.startGesture(_at(tester, 0.5));
      await gesture.moveBy(const Offset(20, 0));
      await gesture.moveTo(_at(tester, 0.9));
      await tester.pump();
      expect(_thumbX(tester), _near(_at(tester, 0.6).dx));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.text('60'), findsOneWidget);
    });

    testWidgets('an off-grid stepped value moves to the next division', (
      tester,
    ) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await pumpField(
        tester,
        _SliderHost(initial: 30, divisions: 4, focusNode: focus),
      );
      focus.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(find.text('50'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(find.text('25'), findsOneWidget);
    });

    testWidgets('continuous keys report exact grid values', (tester) async {
      final values = <double>[];
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await pumpField(
        tester,
        _SliderHost(
          values: values,
          initial: 0,
          max: 1,
          focusNode: focus,
        ),
      );
      focus.requestFocus();
      await tester.pump();
      for (var i = 0; i < 3; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pump();
      }
      expect(values, [0.01, 0.02, 0.03]);
    });

    testWidgets('becoming disabled mid-drag still sends onChangeEnd', (
      tester,
    ) async {
      final log = <String>[];
      final key = GlobalKey<_SliderHostState>();
      await pumpField(tester, _SliderHost(key: key, log: log));
      final gesture = await tester.startGesture(_at(tester, 0.5));
      await gesture.moveBy(const Offset(20, 0));
      await gesture.moveTo(_at(tester, 0.7));
      await tester.pump();
      key.currentState?.disable();
      await tester.pump();
      await tester.pump();
      expect(log.first, 'start 50');
      expect(log.last, 'end 70');
      await gesture.up();
      await tester.pump();
      expect(log.where((entry) => entry.startsWith('end')), hasLength(1));
    });

    testWidgets('thumb targets at the ends stay inside and are hittable', (
      tester,
    ) async {
      for (final initial in [0.0, 100.0]) {
        await pumpField(tester, _SliderHost(initial: initial));
        final track = tester.getRect(_track);
        final target = tester.getRect(
          find.ancestor(of: _thumbs, matching: find.byType(Center)).first,
        );
        expect(target.size, const Size.square(DsSize.touchTargetMobile));
        expect(target.left, greaterThanOrEqualTo(track.left));
        expect(target.right, lessThanOrEqualTo(track.right));
      }
      // The outer edge of the start thumb target moves it.
      await pumpField(tester, const _SliderHost(initial: 10));
      final track = tester.getRect(_track);
      await tester.tapAt(Offset(track.left + 1, track.center.dy));
      await tester.pumpAndSettle();
      expect(find.text('0'), findsOneWidget);
    });
  });

  group('DsRangeSlider review fixes', () {
    testWidgets('callbacks come in order for drag, keyboard and semantics', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final log = <String>[];
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await pumpField(
        tester,
        _RangeHost(
          initial: const RangeValues(20, 80),
          log: log,
          focusNode: focus,
        ),
      );
      final gesture = await tester.startGesture(_at(tester, 0.8));
      await gesture.moveBy(const Offset(10, 0));
      await gesture.moveTo(_at(tester, 0.9));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(log.first, 'start 20-80');
      expect(log[1], startsWith('changed 20-'));
      expect(log.last, 'end 20-90');

      log.clear();
      focus.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(log, ['start 20-90', 'changed 21-90', 'end 21-90']);

      log.clear();
      tester.semantics.performAction(
        find.semantics.byLabel('Price, maximum'),
        SemanticsAction.decrease,
      );
      await tester.pump();
      expect(log, ['start 21-90', 'changed 21-89', 'end 21-89']);
      handle.dispose();
    });

    testWidgets('RTL: the lower thumb is on the right', (tester) async {
      await pumpField(
        tester,
        const Directionality(
          textDirection: TextDirection.rtl,
          child: _RangeHost(initial: RangeValues(20, 80)),
        ),
      );
      expect(_thumbX(tester), _near(_at(tester, 0.8).dx));
      expect(_thumbX(tester, 1), _near(_at(tester, 0.2).dx));
      await tester.tapAt(_at(tester, 0.9));
      await tester.pumpAndSettle();
      expect(find.text('10–80'), findsOneWidget);
    });

    testWidgets('disabled and read-only ignore input; flags reported', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      for (final availability in [
        DsFieldAvailability.disabled,
        DsFieldAvailability.readOnly,
      ]) {
        final log = <String>[];
        await pumpField(
          tester,
          _RangeHost(
            initial: const RangeValues(20, 80),
            log: log,
            availability: availability,
          ),
        );
        await tester.tapAt(_at(tester, 0.5));
        await tester.pumpAndSettle();
        expect(log, isEmpty, reason: availability.name);
        expect(find.text('20–80'), findsOneWidget);
        final data = tester
            .getSemantics(find.bySemanticsLabel('Price, minimum'))
            .getSemanticsData();
        expect(data.hasAction(SemanticsAction.increase), isFalse);
        if (availability.isReadOnly) {
          expect(data.flagsCollection.isReadOnly, isTrue);
          expect(data.flagsCollection.isEnabled, Tristate.isTrue);
        } else {
          expect(data.flagsCollection.isEnabled, Tristate.isFalse);
        }
      }
      handle.dispose();
    });
  });

  group('DsRangeField review fixes', () {
    final inputs = find.byType(EditableText);
    String textOf(WidgetTester tester, int index) =>
        tester.widget<EditableText>(inputs.at(index)).controller.text;

    testWidgets('a rejected change is replaced by the parent value', (
      tester,
    ) async {
      final log = <DsNumberRange>[];
      await pumpField(tester, _FieldHost(log: log, reject: true));
      await tester.enterText(inputs.at(0), '20');
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pump();
      expect(log.last, const DsNumberRange(start: 20, end: 35));
      expect(textOf(tester, 0), '18');
    });

    testWidgets('a parent change during an edit wins when it ends', (
      tester,
    ) async {
      final key = GlobalKey<_FieldHostState>();
      await pumpField(tester, _FieldHost(key: key));
      await tester.enterText(inputs.at(0), '25');
      key.currentState?.set(const DsNumberRange(start: 30, end: 40));
      await tester.pump();
      expect(textOf(tester, 0), '25');
      expect(textOf(tester, 1), '40');
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pump();
      expect(textOf(tester, 0), '30');
    });

    testWidgets('unreadable, pasted, long and padded texts', (tester) async {
      final log = <DsNumberRange>[];
      await pumpField(tester, _FieldHost(log: log, min: -20, max: 40));
      await tester.enterText(inputs.at(0), '-');
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pump();
      expect(find.text('Enter a whole number'), findsOneWidget);
      expect(textOf(tester, 0), '-');
      expect(
        inputSemantics(tester, inputs.at(0)).validationResult,
        SemanticsValidationResult.invalid,
      );

      await tester.enterText(inputs.at(1), '1 000');
      expect(textOf(tester, 1), '1000');
      await tester.enterText(inputs.at(1), '20-30');
      expect(textOf(tester, 1), '1000');
      await tester.enterText(inputs.at(1), '1234567890');
      expect(textOf(tester, 1), '1000');
      await tester.enterText(inputs.at(1), '007');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(textOf(tester, 1), '7');
      expect(log.last, const DsNumberRange(end: 7));
    });

    testWidgets('unsigned limits take no minus', (tester) async {
      await pumpField(tester, const _FieldHost());
      await tester.enterText(inputs.at(0), '-5');
      expect(textOf(tester, 0), '18');
    });

    testWidgets('dragging the end thumb keeps an empty start empty', (
      tester,
    ) async {
      final log = <DsNumberRange>[];
      await pumpField(
        tester,
        _FieldHost(log: log, initial: const DsNumberRange(end: 35)),
      );
      final gesture = await tester.startGesture(_at(tester, 17 / 81));
      await gesture.moveBy(const Offset(20, 0));
      await gesture.moveTo(_at(tester, 42 / 81));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(textOf(tester, 0), '');
      expect(log.last, const DsNumberRange(end: 60));
    });

    testWidgets('an empty errorText is no error', (tester) async {
      await pumpField(tester, const _FieldHost(errorText: ''));
      expect(find.text('Inclusive'), findsOneWidget);
    });

    testWidgets('a reversed pair is previewed in order; a drag sorts it', (
      tester,
    ) async {
      final log = <DsNumberRange>[];
      await pumpField(
        tester,
        _FieldHost(
          log: log,
          initial: const DsNumberRange(start: 40, end: 20),
        ),
      );
      expect(_thumbX(tester), _near(_at(tester, 2 / 81).dx));
      expect(_thumbX(tester, 1), _near(_at(tester, 22 / 81).dx));
      final gesture = await tester.startGesture(_at(tester, 22 / 81));
      await gesture.moveBy(const Offset(20, 0));
      await gesture.moveTo(_at(tester, 32 / 81));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(textOf(tester, 0), '20');
      expect(textOf(tester, 1), '50');
      expect(log.last, const DsNumberRange(start: 20, end: 50));
    });

    testWidgets('preview thumbs never cross', (tester) async {
      final log = <DsNumberRange>[];
      await pumpField(tester, _FieldHost(log: log));
      final gesture = await tester.startGesture(_at(tester, 0));
      await gesture.moveBy(const Offset(20, 0));
      await gesture.moveTo(_at(tester, 0.9));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(log.last, const DsNumberRange(start: 35, end: 35));
    });

    testWidgets('disabled: label and preview at 38 %', (tester) async {
      await pumpField(
        tester,
        const _FieldHost(availability: DsFieldAvailability.disabled),
      );
      for (final target in [find.text('Participant age'), _track]) {
        expect(
          tester
              .widget<Opacity>(
                find.ancestor(of: target, matching: find.byType(Opacity)).first,
              )
              .opacity,
          DsState.disabledContent,
        );
      }
    });

    testWidgets('read-only: typing is ignored', (tester) async {
      final log = <DsNumberRange>[];
      await pumpField(
        tester,
        _FieldHost(log: log, availability: DsFieldAvailability.readOnly),
      );
      await tester.tap(inputs.at(0));
      await tester.pump();
      tester.testTextInput.enterText('50');
      await tester.pump();
      expect(textOf(tester, 0), '18');
      expect(log, isEmpty);
    });
  });

  testWidgets('no overflow at 320 and 840 wide with text scale 2', (
    tester,
  ) async {
    for (final width in [320.0, 840.0]) {
      await pumpField(
        tester,
        const Column(
          children: [
            _SliderHost(),
            _RangeHost(initial: RangeValues(20, 80)),
            _FieldHost(),
          ],
        ),
        width: width,
        textScale: 2,
      );
      expect(tester.takeException(), isNull, reason: '$width');
    }
  });
}
