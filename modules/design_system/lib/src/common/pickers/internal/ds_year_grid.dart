import 'package:design_system/src/common/pickers/internal/ds_calendar_day.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// The years of a date picker, [firstYear]…[lastYear], as a scrollable grid
/// of three columns of `.Shared/Internal/CalendarDay` pills with a
/// scrollbar. The [selectedYear] is Selected and centred when the grid
/// appears; [currentYear] has the Today dot. A tap reports the year to
/// [onYear].
///
/// [focusedYear] carries the keyboard focus ring (null draws none);
/// [scrollToYear] is kept in view as the keyboard moves it. [move] maps a
/// key to the next year.
class DsYearGrid extends StatefulWidget {
  const DsYearGrid({
    required this.firstYear,
    required this.lastYear,
    required this.selectedYear,
    required this.scrollToYear,
    required this.currentYear,
    required this.onYear,
    this.focusedYear,
    super.key,
  });

  final int firstYear;
  final int lastYear;
  final int selectedYear;
  final int? focusedYear;
  final int scrollToYear;
  final int currentYear;
  final ValueChanged<int> onYear;

  /// Years per row.
  static const int columns = 3;

  /// Rows that fit without scrolling.
  static const int visibleRows = 5;

  /// The year a grid key moves to from [from], within the bounds, or null
  /// when [key] is not a grid key: the arrows a year or a row, Page Up /
  /// Page Down a screen of rows, Home / End the ends of the row.
  static int? move({
    required int from,
    required LogicalKeyboardKey key,
    required int firstYear,
    required int lastYear,
    required TextDirection textDirection,
  }) {
    final rtl = textDirection == TextDirection.rtl;
    final column = (from - firstYear) % columns;
    final target = switch (key) {
      LogicalKeyboardKey.arrowLeft => from + (rtl ? 1 : -1),
      LogicalKeyboardKey.arrowRight => from + (rtl ? -1 : 1),
      LogicalKeyboardKey.arrowUp => from - columns,
      LogicalKeyboardKey.arrowDown => from + columns,
      LogicalKeyboardKey.pageUp => from - columns * visibleRows,
      LogicalKeyboardKey.pageDown => from + columns * visibleRows,
      LogicalKeyboardKey.home => from - column,
      LogicalKeyboardKey.end => from + (columns - 1 - column),
      _ => null,
    };
    if (target == null) return null;
    return target.clamp(firstYear, lastYear);
  }

  @override
  State<DsYearGrid> createState() => _DsYearGridState();
}

class _DsYearGridState extends State<DsYearGrid> {
  static const double _rowHeight =
      DsSize.calendarDayHeight + DsSpacing.spacing12;
  static const double _viewportHeight =
      DsYearGrid.visibleRows * _rowHeight - DsSpacing.spacing12;

  late final ScrollController _controller;

  int get _count => widget.lastYear - widget.firstYear + 1;

  double _rowTop(int year) =>
      ((year - widget.firstYear) ~/ DsYearGrid.columns) * _rowHeight;

  @override
  void initState() {
    super.initState();
    // Puts the selected row in the middle of the window.
    final offset = _rowTop(widget.selectedYear) - _rowHeight * 2;
    _controller = ScrollController(
      initialScrollOffset: offset < 0 ? 0 : offset,
    );
  }

  @override
  void didUpdateWidget(DsYearGrid oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scrollToYear != widget.scrollToYear) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
    }
  }

  /// Scrolls the least that shows the row of [DsYearGrid.scrollToYear].
  void _reveal() {
    if (!mounted || !_controller.hasClients) return;
    final top = _rowTop(widget.scrollToYear);
    final position = _controller.position;
    final target = top < position.pixels
        ? top
        : top + DsSize.calendarDayHeight > position.pixels + _viewportHeight
        ? top + DsSize.calendarDayHeight - _viewportHeight
        : null;
    if (target != null) {
      _controller.jumpTo(target.clamp(0, position.maxScrollExtent));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _viewportHeight,
      child: Scrollbar(
        controller: _controller,
        thumbVisibility: true,
        child: GridView.builder(
          controller: _controller,
          padding: EdgeInsets.zero,
          itemCount: _count,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: DsYearGrid.columns,
            mainAxisExtent: DsSize.calendarDayHeight,
            mainAxisSpacing: DsSpacing.spacing12,
          ),
          itemBuilder: (context, index) {
            final year = widget.firstYear + index;
            return DsCalendarDay(
              label: '$year',
              semanticLabel: '$year',
              selected: year == widget.selectedYear,
              today: year == widget.currentYear,
              focused: year == widget.focusedYear,
              onTap: () => widget.onYear(year),
            );
          },
        ),
      ),
    );
  }
}
