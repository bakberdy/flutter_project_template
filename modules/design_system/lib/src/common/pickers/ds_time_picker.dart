import 'package:design_system/src/common/actions/ds_button.dart';
import 'package:design_system/src/common/overlays/internal/ds_overlay_route.dart';
import 'package:design_system/src/common/pickers/ds_picker_style.dart';
import 'package:design_system/src/common/pickers/internal/ds_native_pickers.dart';
import 'package:design_system/src/common/pickers/internal/ds_picker_overlay.dart';
import 'package:design_system/src/common/pickers/internal/ds_picker_surface.dart';
import 'package:design_system/src/common/pickers/internal/ds_time_wheel.dart';
import 'package:design_system/src/common/selection/ds_filter_chip.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/extensions/design_system_localization_x.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/TimePicker` (wheel): a 24-hour time —
/// padding 16, gap 24: the optional [title], the wheel (hours ":" minutes,
/// the chosen values in `display/medium` on a `Surface Container High`
/// band, one neighbour above and below at 50 %), the optional quick-time
/// chips (`Chip/Filter`, 8 apart), the optional [timezoneLabel]
/// (`body/small` `On Surface Variant`, centred) and Done (`Button/Primary`
/// Medium, full width).
///
/// Hours and minutes are two adjustable controls ("Hours", "Minutes" for
/// screen readers): Arrow Up / Down, a drag, the mouse wheel or a tap on a
/// neighbour moves one step and wraps. Minutes move by [minuteStep]. A
/// chip of [quickTimes] sets both; the chip of the current time shows
/// Selected. Done reports the time to [onConfirm].
///
/// [framed] draws the Figma surface; [DsTimePicker.show] puts the
/// panel unframed in a bottom sheet.
class DsTimePicker extends StatefulWidget {
  DsTimePicker({
    required this.confirmLabel,
    required this.onConfirm,
    this.title,
    this.initialTime,
    this.minuteStep = 1,
    this.quickTimes = const [],
    this.timezoneLabel,
    this.onChanged,
    this.framed = true,
    this.autofocus = false,
    super.key,
  }) : assert(confirmLabel != '', 'The confirm button needs a label'),
       assert(
         minuteStep > 0 && minuteStep < 60 && 60 % minuteStep == 0,
         'minuteStep divides an hour',
       ),
       assert(
         quickTimes.every((time) => time.minute % minuteStep == 0),
         'Quick times fit minuteStep',
       );

  /// Figma `Title`; null hides it.
  final String? title;

  /// Label of Done ("Готово").
  final String confirmLabel;
  final ValueChanged<TimeOfDay> onConfirm;

  /// Shown when the picker opens (minutes rounded down to [minuteStep]);
  /// defaults to the device time.
  final TimeOfDay? initialTime;

  /// Minutes between two wheel values; divides 60.
  final int minuteStep;

  /// Figma quick-time chips; empty is `Show Quick Times=false`. Their
  /// minutes fit [minuteStep] (in release a chip off the step is snapped
  /// down to it).
  final List<TimeOfDay> quickTimes;

  /// Figma `Timezone Label` ("Время Алматы"); null hides it.
  final String? timezoneLabel;

  /// Called on every change, before Done.
  final ValueChanged<TimeOfDay>? onChanged;

  final bool framed;

  /// Gives the hours wheel the keyboard focus when the picker appears;
  /// `show` passes true, inline pickers leave it to the user.
  final bool autofocus;

  /// Opens a time picker and completes with the confirmed time, or null when
  /// dismissed. With [style] `DsPickerStyle.native` (the default) it is the
  /// platform picker: the Cupertino time wheels in a sheet on iOS, the
  /// Material time dialog elsewhere; the minute is stepped down to
  /// [minuteStep], and [quickTimes] and [timezoneLabel] are not shown. With
  /// `DsPickerStyle.designSystem` it is this picker in a bottom sheet. Focus
  /// returns to the opener when it closes. The picker opens on the nearest
  /// navigator unless [useRootNavigator] (as `DsBottomSheet.show`).
  static Future<TimeOfDay?> show(
    BuildContext context, {
    required String confirmLabel,
    String? title,
    TimeOfDay? initialTime,
    int minuteStep = 1,
    List<TimeOfDay> quickTimes = const [],
    String? timezoneLabel,
    bool useRootNavigator = false,
    DsPickerStyle style = DsPickerStyle.native,
  }) {
    if (style == DsPickerStyle.native) {
      return DsNativePickers.time(
        context,
        confirmLabel: confirmLabel,
        title: title,
        initialTime: initialTime,
        minuteStep: minuteStep,
        useRootNavigator: useRootNavigator,
      );
    }
    return DsPickerOverlay.open<TimeOfDay>(
      context,
      useRootNavigator: useRootNavigator,
      builder: (overlay) => DsTimePicker(
        title: title,
        confirmLabel: confirmLabel,
        initialTime: initialTime,
        minuteStep: minuteStep,
        quickTimes: quickTimes,
        timezoneLabel: timezoneLabel,
        framed: false,
        autofocus: true,
        onConfirm: (time) => DsOverlayRoute.close<TimeOfDay>(overlay, time),
      ),
    );
  }

  @override
  State<DsTimePicker> createState() => _DsTimePickerState();
}

class _DsTimePickerState extends State<DsTimePicker> {
  static const int _hoursPerDay = TimeOfDay.hoursPerDay;
  static const int _minutesPerHour = TimeOfDay.minutesPerHour;

  static final List<int> _hours = [for (var h = 0; h < _hoursPerDay; h++) h];
  late List<int> _minutes;
  late TimeOfDay _time;

  @override
  void initState() {
    super.initState();
    _minutes = _minutesFor(widget.minuteStep);
    _time = _snapped(widget.initialTime ?? TimeOfDay.now());
  }

  @override
  void didUpdateWidget(DsTimePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.minuteStep != widget.minuteStep) {
      _minutes = _minutesFor(widget.minuteStep);
      _time = _snapped(_time);
    }
    final initial = widget.initialTime;
    if (initial != null && initial != oldWidget.initialTime) {
      _time = _snapped(initial);
    }
  }

  static List<int> _minutesFor(int step) => [
    for (var m = 0; m < _minutesPerHour; m += step) m,
  ];

  /// [time] with its minutes rounded down to the step.
  TimeOfDay _snapped(TimeOfDay time) => time.replacing(
    minute: time.minute - time.minute % widget.minuteStep,
  );

  void _set(TimeOfDay value) {
    final time = _snapped(value);
    if (time == _time) return;
    setState(() => _time = time);
    widget.onChanged?.call(time);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final text = context.dsText;
    final l10n = context.designL10n;
    final title = widget.title;
    final timezone = widget.timezoneLabel;
    final quickTimes = widget.quickTimes;

    return DsPickerSurface(
      framed: widget.framed,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: DsSpacing.spacing24,
        children: [
          if (title != null)
            Semantics(
              header: true,
              child: Text(
                title,
                style: text.titleLarge?.copyWith(color: scheme.onSurface),
              ),
            ),
          // Very large text scales the wheel down instead of overflowing.
          LayoutBuilder(
            builder: (context, constraints) => FittedBox(
              fit: BoxFit.scaleDown,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: constraints.maxWidth),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Positioned.fill(child: _WheelBand()),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: DsSpacing.spacing24,
                      children: [
                        DsTimeWheel(
                          label: l10n.timePickerHours,
                          autofocus: widget.autofocus,
                          values: _hours,
                          index: _time.hour,
                          onChanged: (index) =>
                              _set(_time.replacing(hour: _hours[index])),
                        ),
                        ExcludeSemantics(
                          child: Text(
                            ':',
                            style: text.displayMedium?.copyWith(
                              color: scheme.onSurface,
                            ),
                          ),
                        ),
                        DsTimeWheel(
                          label: l10n.timePickerMinutes,
                          values: _minutes,
                          // The time is always on the step.
                          index: _time.minute ~/ widget.minuteStep,
                          onChanged: (index) =>
                              _set(_time.replacing(minute: _minutes[index])),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (quickTimes.isNotEmpty)
            Wrap(
              alignment: WrapAlignment.center,
              spacing: DsSpacing.spacing8,
              runSpacing: DsSpacing.spacing8,
              children: [
                for (final time in quickTimes)
                  DsFilterChip(
                    label: MaterialLocalizations.of(
                      context,
                    ).formatTimeOfDay(time, alwaysUse24HourFormat: true),
                    selected: _snapped(time) == _time,
                    onSelected: (_) => _set(time),
                  ),
              ],
            ),
          if (timezone != null)
            Text(
              timezone,
              textAlign: TextAlign.center,
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          DsButton(
            label: widget.confirmLabel,
            onPressed: () => widget.onConfirm(_time),
          ),
        ],
      ),
    );
  }
}

/// `Selection band`: the full-width `Surface Container High` strip
/// (Corner/Large) behind the chosen values, sized by invisible copies of
/// the wheel rows so it follows the text scale.
class _WheelBand extends StatelessWidget {
  const _WheelBand();

  @override
  Widget build(BuildContext context) {
    final text = context.dsText;
    const sample = '00';
    return ExcludeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: DsSpacing.spacing8,
        children: [
          Visibility.maintain(
            visible: false,
            child: Text(sample, style: text.headlineSmall),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: context.dsColors.surfaceContainerHigh,
              borderRadius: DsShape.radiusLarge,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: DsSpacing.spacing8,
              ),
              child: Visibility.maintain(
                visible: false,
                child: Text(sample, style: text.displayMedium),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
