import 'package:design_system/src/common/pickers/internal/ds_calendar_dates.dart';
import 'package:design_system/src/common/pickers/internal/ds_calendar_day.dart';
import 'package:design_system/src/common/pickers/internal/ds_calendar_text.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/extensions/design_system_localization_x.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:material_ui/material_ui.dart';

/// `Weekdays` and `Calendar grid` of one month: the weekday names
/// (`label/medium` `On Surface Variant`) in the locale's order, then six
/// week rows of seven equal cells. Days of other months are empty cells.
///
/// A single date is [start] with [end] null. A period from [start] to [end]
/// draws the `Secondary Container` band from the centre of its first day
/// to the centre of its last, running to the row ends between them.
class DsCalendarGrid extends StatelessWidget {
  const DsCalendarGrid({
    required this.month,
    required this.today,
    required this.isEnabled,
    required this.onDayTap,
    required this.gap,
    this.start,
    this.end,
    this.focused,
    super.key,
  });

  final DateTime month;
  final DateTime today;
  final DateTime? start;
  final DateTime? end;

  /// The day with the keyboard focus ring; null draws none.
  final DateTime? focused;
  final bool Function(DateTime date) isEnabled;
  final ValueChanged<DateTime> onDayTap;

  /// Space between the weekday row and the grid.
  final double gap;

  @override
  Widget build(BuildContext context) {
    final firstDayOfWeekIndex = MaterialLocalizations.of(
      context,
    ).firstDayOfWeekIndex;
    final text = DsCalendarText.of(context);
    final leading = DsCalendarDates.leadingCells(month, firstDayOfWeekIndex);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: gap,
      children: [
        ExcludeSemantics(
          child: Row(
            children: [
              for (final weekday in text.weekdays(firstDayOfWeekIndex))
                Expanded(
                  child: Text(
                    weekday,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.clip,
                    style: context.dsText.labelMedium?.copyWith(
                      color: context.dsColors.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var week = 0; week < DsCalendarDates.weeksShown; week++)
              _Week(
                grid: this,
                text: text,
                firstCell: week * DsCalendarDates.daysInWeek - leading,
              ),
          ],
        ),
      ],
    );
  }
}

/// One row: seven cells and, when a period crosses it, its band.
class _Week extends StatelessWidget {
  const _Week({
    required this.grid,
    required this.text,
    required this.firstCell,
  });

  final DsCalendarGrid grid;
  final DsCalendarText text;

  /// Day offset of the first cell from the first day of the month
  /// (negative for empty leading cells).
  final int firstCell;

  @override
  Widget build(BuildContext context) {
    final month = grid.month;
    final days = DsCalendarDates.daysIn(month);
    const columns = DsCalendarDates.daysInWeek;
    final dates = <DateTime?>[
      for (var column = 0; column < columns; column++)
        if (firstCell + column >= 0 && firstCell + column < days)
          DateTime(month.year, month.month, firstCell + column + 1)
        else
          null,
    ];
    final start = grid.start;
    final end = grid.end;
    final period =
        start != null && end != null && !DsCalendarDates.sameDay(start, end);

    bool inPeriod(DateTime date) =>
        period && !date.isBefore(start) && !date.isAfter(end);

    // The band in half cells from the start edge.
    int? bandFrom;
    int? bandTo;
    for (var column = 0; column < columns; column++) {
      final date = dates[column];
      if (date == null || !inPeriod(date)) continue;
      final isStart = DsCalendarDates.sameDay(date, start);
      final isEnd = DsCalendarDates.sameDay(date, end);
      bandFrom ??= column * 2 + (isStart ? 1 : 0);
      bandTo = column * 2 + (isEnd ? 1 : 2);
    }

    final cells = Row(
      children: [
        for (final date in dates)
          Expanded(
            child: date == null
                ? const SizedBox.shrink()
                : _Day(grid: grid, text: text, date: date, inPeriod: inPeriod),
          ),
      ],
    );
    final from = bandFrom;
    final to = bandTo;
    if (from == null || to == null) return cells;

    return Stack(
      children: [
        Positioned.fill(
          child: Row(
            // The band has no child, so it takes the row height from here.
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (from > 0) Spacer(flex: from),
              Expanded(
                flex: to - from,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: context.dsColors.secondaryContainer,
                    borderRadius: DsShape.radiusFull,
                  ),
                ),
              ),
              if (to < columns * 2) Spacer(flex: columns * 2 - to),
            ],
          ),
        ),
        cells,
      ],
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({
    required this.grid,
    required this.text,
    required this.date,
    required this.inPeriod,
  });

  final DsCalendarGrid grid;
  final DsCalendarText text;
  final DateTime date;
  final bool Function(DateTime date) inPeriod;

  @override
  Widget build(BuildContext context) {
    final l10n = context.designL10n;
    final isStart = DsCalendarDates.sameDay(date, grid.start);
    final isEnd = DsCalendarDates.sameDay(date, grid.end);
    final period =
        grid.end != null &&
        !DsCalendarDates.sameDay(
          grid.start,
          grid.end,
        );
    final today = DsCalendarDates.sameDay(date, grid.today);
    final between = inPeriod(date) && !isStart && !isEnd;
    final label = [
      text.dayLabel(date),
      if (today) l10n.pickerToday,
      if (period && isStart) l10n.pickerRangeStart,
      if (period && isEnd) l10n.pickerRangeEnd,
      if (between) l10n.pickerInRange,
    ].join(', ');

    return DsCalendarDay(
      label: '${date.day}',
      semanticLabel: label,
      selected: isStart || isEnd,
      inRange: between,
      today: today,
      focused: DsCalendarDates.sameDay(date, grid.focused),
      enabled: grid.isEnabled(date),
      onTap: () => grid.onDayTap(date),
    );
  }
}
