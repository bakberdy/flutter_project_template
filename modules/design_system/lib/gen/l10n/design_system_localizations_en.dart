// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'design_system_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class DesignSystemLocalizationsEn extends DesignSystemLocalizations {
  DesignSystemLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String countryDialCodeOption(String dialCode, String countryCode) {
    return '$dialCode ($countryCode)';
  }

  @override
  String get appleButtonSignIn => 'Sign in with Apple';

  @override
  String get appleButtonSignUp => 'Sign up with Apple';

  @override
  String get appleButtonContinue => 'Continue with Apple';

  @override
  String get googleButtonSignIn => 'Sign in with Google';

  @override
  String get googleButtonSignUp => 'Sign up with Google';

  @override
  String get googleButtonContinue => 'Continue with Google';

  @override
  String get actionLoading => 'Loading';

  @override
  String get fieldClear => 'Clear';

  @override
  String get passwordShow => 'Show password';

  @override
  String get passwordHide => 'Hide password';

  @override
  String get numberIncrease => 'Increase';

  @override
  String get numberDecrease => 'Decrease';

  @override
  String get phoneCountryCode => 'Country code';

  @override
  String get countryKazakhstan => 'Kazakhstan';

  @override
  String get countryRussia => 'Russia';

  @override
  String get countryUnitedStates => 'United States';

  @override
  String get countryUnitedKingdom => 'United Kingdom';

  @override
  String fieldCounter(int count, int max) {
    return '$count / $max';
  }

  @override
  String get searchClear => 'Clear search';

  @override
  String get searchRemoveRecent => 'Remove from history';

  @override
  String chipRemove(String label) {
    return 'Remove $label';
  }

  @override
  String galleryCounter(int current, int total) {
    return '$current of $total';
  }

  @override
  String get galleryPrevious => 'Previous image';

  @override
  String get galleryNext => 'Next image';

  @override
  String get imageEmpty => 'No image';

  @override
  String get imageError => 'Couldn\'t load image';

  @override
  String get feedbackClose => 'Close';

  @override
  String get pickerPreviousMonth => 'Previous month';

  @override
  String get pickerNextMonth => 'Next month';

  @override
  String get pickerChooseYear => 'Choose year';

  @override
  String get pickerToday => 'Today';

  @override
  String get pickerRangeStart => 'Start of period';

  @override
  String get pickerRangeEnd => 'End of period';

  @override
  String get pickerInRange => 'In period';

  @override
  String get timePickerHours => 'Hours';

  @override
  String get timePickerMinutes => 'Minutes';

  @override
  String get imageViewerLoading => 'Loading photo…';

  @override
  String get imageViewerErrorDescription =>
      'Check your internet connection and open the photo again.';

  @override
  String fieldDateInvalid(String example) {
    return 'Enter the date as $example';
  }

  @override
  String fieldDateOutOfRange(String first, String last) {
    return 'Choose a date from $first to $last';
  }

  @override
  String fieldDateRangeInvalid(String example) {
    return 'Enter the period as $example';
  }

  @override
  String get fieldDateRangeOrder => 'The end of the period is before its start';

  @override
  String fieldTimeInvalid(String example) {
    return 'Enter the time as $example';
  }

  @override
  String get fieldShowOptions => 'Show options';

  @override
  String get fieldOpenCalendar => 'Open calendar';

  @override
  String get fieldOpenTimePicker => 'Choose time';

  @override
  String comboboxResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results',
      one: '1 result',
      zero: 'No results',
    );
    return '$_temp0';
  }

  @override
  String get fieldDateUnavailable => 'This day is not available';

  @override
  String fieldTimeStep(int step) {
    return 'Choose minutes in steps of $step';
  }

  @override
  String rangeValue(String start, String end) {
    return '$start–$end';
  }

  @override
  String rangeSliderStart(String label) {
    return '$label, minimum';
  }

  @override
  String rangeSliderEnd(String label) {
    return '$label, maximum';
  }

  @override
  String rangeFieldInput(String label, String limit) {
    return '$label, $limit';
  }

  @override
  String get rangeFieldOrder =>
      'The minimum must not be greater than the maximum';

  @override
  String rangeFieldBounds(int min, int max) {
    return 'Enter a value from $min to $max';
  }

  @override
  String get rangeFieldInvalid => 'Enter a whole number';

  @override
  String get breadcrumbsLabel => 'Breadcrumbs';

  @override
  String stepPosition(int index, int count) {
    return 'Step $index of $count';
  }

  @override
  String get stepCompleted => 'Completed';

  @override
  String get stepCurrent => 'Current step';

  @override
  String get stepUpcoming => 'Next step';

  @override
  String get stepError => 'Needs fixing';

  @override
  String stepIndicatorText(int current, int count) {
    return 'Step $current of $count';
  }

  @override
  String get stepLater => 'Upcoming';

  @override
  String breadcrumbsCollapsed(int count) {
    return '$count more';
  }

  @override
  String get appBarBack => 'Back';

  @override
  String get paginationPrevious => 'Previous page';

  @override
  String get paginationNext => 'Next page';

  @override
  String paginationLabel(int current, int count) {
    return 'Page $current of $count';
  }

  @override
  String get appBarClose => 'Close';

  @override
  String get appBarMenu => 'Open menu';

  @override
  String get tableSelectAll => 'Select all rows';

  @override
  String get tableSelectRow => 'Select row';

  @override
  String get tableSortedAscending => 'Sorted ascending';

  @override
  String get tableSortedDescending => 'Sorted descending';

  @override
  String get tableClearSelection => 'Clear selection';

  @override
  String get tableLoading => 'Loading table';

  @override
  String paginationPage(int page) {
    return 'Page $page';
  }

  @override
  String get pageLayoutSkipToContent => 'Skip to main content';

  @override
  String get splitPaneResize => 'Resize panes';

  @override
  String resizablePanelResize(String title) {
    return 'Resize $title';
  }

  @override
  String get navigationRailMenu => 'Open menu';

  @override
  String get navigationLabel => 'Navigation';

  @override
  String get fieldDatePlaceholder => 'DD.MM.YYYY';

  @override
  String get fieldDayMonthPlaceholder => 'DD.MM';

  @override
  String get fieldTimePlaceholder => 'HH:MM';
}
