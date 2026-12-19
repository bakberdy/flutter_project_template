import 'package:cupertino_ui/cupertino_ui.dart'
    show
        CupertinoButton,
        CupertinoDatePicker,
        CupertinoDatePickerMode,
        CupertinoTextThemeData,
        CupertinoTheme,
        CupertinoThemeData;
import 'package:design_system/src/common/containers/ds_divider.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// The iOS picker sheet: a bar with Cancel, the optional [title] and the
/// confirm action over the Cupertino date or time wheels. Cancel and a tap
/// on the scrim complete with null; the confirm action pops the value the
/// wheels show. Colours come from the theme, so the sheet follows light and
/// dark like the rest of the app.
class DsCupertinoPickerSheet extends StatefulWidget {
  const DsCupertinoPickerSheet({
    required this.mode,
    required this.initialValue,
    required this.confirmLabel,
    required this.cancelLabel,
    this.title,
    this.minimumDate,
    this.maximumDate,
    this.minuteInterval = 1,
    this.use24hFormat = false,
    this.selectableDayPredicate,
    super.key,
  });

  final CupertinoDatePickerMode mode;
  final DateTime initialValue;
  final String confirmLabel;
  final String cancelLabel;
  final String? title;
  final DateTime? minimumDate;
  final DateTime? maximumDate;
  final int minuteInterval;
  final bool use24hFormat;
  final SelectableDayPredicate? selectableDayPredicate;

  @override
  State<DsCupertinoPickerSheet> createState() => _DsCupertinoPickerSheetState();
}

class _DsCupertinoPickerSheetState extends State<DsCupertinoPickerSheet> {
  late DateTime _value = widget.initialValue;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final title = widget.title;
    final wheelText = const CupertinoTextThemeData().dateTimePickerTextStyle
        .copyWith(color: scheme.onSurface);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(DsShape.large),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                _SheetAction(
                  label: widget.cancelLabel,
                  onPressed: () => Navigator.of(context).pop(),
                ),
                Expanded(
                  child: title == null
                      ? const SizedBox.shrink()
                      : Text(
                          title,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.dsTextEmphasized.titleMedium.copyWith(
                            color: scheme.onSurface,
                          ),
                        ),
                ),
                _SheetAction(
                  label: widget.confirmLabel,
                  emphasized: true,
                  onPressed: () => Navigator.of(context).pop(_value),
                ),
              ],
            ),
            const DsDivider(),
            SizedBox(
              height: DsSize.nativePickerWheel,
              child: CupertinoTheme(
                data: CupertinoThemeData(
                  brightness: scheme.brightness,
                  primaryColor: scheme.primary,
                  textTheme: CupertinoTextThemeData(
                    dateTimePickerTextStyle: wheelText,
                  ),
                ),
                child: CupertinoDatePicker(
                  mode: widget.mode,
                  initialDateTime: widget.initialValue,
                  minimumDate: widget.minimumDate,
                  maximumDate: widget.maximumDate,
                  minimumYear: widget.minimumDate?.year ?? 1,
                  maximumYear: widget.maximumDate?.year,
                  minuteInterval: widget.minuteInterval,
                  use24hFormat: widget.use24hFormat,
                  selectableDayPredicate: widget.selectableDayPredicate,
                  onDateTimeChanged: (value) => _value = value,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A text action of the sheet bar, in the primary colour; the confirm one is
/// emphasized, as on iOS.
class _SheetAction extends StatelessWidget {
  const _SheetAction({
    required this.label,
    required this.onPressed,
    this.emphasized = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final style = emphasized
        ? context.dsTextEmphasized.labelLarge
        : context.dsText.labelLarge;
    return CupertinoButton(
      padding: const EdgeInsets.symmetric(horizontal: DsSpacing.spacing16),
      onPressed: onPressed,
      child: Text(
        label,
        style: style?.copyWith(color: context.dsColors.primary),
      ),
    );
  }
}
