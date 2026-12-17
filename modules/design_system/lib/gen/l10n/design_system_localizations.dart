// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'design_system_localizations_en.dart';
import 'design_system_localizations_kk.dart';
import 'design_system_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of DesignSystemLocalizations
/// returned by `DesignSystemLocalizations.of(context)`.
///
/// Applications need to include `DesignSystemLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/design_system_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: DesignSystemLocalizations.localizationsDelegates,
///   supportedLocales: DesignSystemLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the DesignSystemLocalizations.supportedLocales
/// property.
abstract class DesignSystemLocalizations {
  DesignSystemLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static DesignSystemLocalizations of(BuildContext context) {
    return Localizations.of<DesignSystemLocalizations>(
      context,
      DesignSystemLocalizations,
    )!;
  }

  static const LocalizationsDelegate<DesignSystemLocalizations> delegate =
      _DesignSystemLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('kk'),
    Locale('ru'),
  ];

  /// No description provided for @countryDialCodeOption.
  ///
  /// In en, this message translates to:
  /// **'{dialCode} ({countryCode})'**
  String countryDialCodeOption(String dialCode, String countryCode);

  /// Title of Shared/Button/Apple, purpose sign in. Wording fixed by Apple HIG.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Apple'**
  String get appleButtonSignIn;

  /// Title of Shared/Button/Apple, purpose sign up. Wording fixed by Apple HIG.
  ///
  /// In en, this message translates to:
  /// **'Sign up with Apple'**
  String get appleButtonSignUp;

  /// Title of Shared/Button/Apple, purpose continue. Wording fixed by Apple HIG.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get appleButtonContinue;

  /// Title of Shared/Button/Google, purpose sign in. Wording fixed by Google branding guidelines.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get googleButtonSignIn;

  /// Title of Shared/Button/Google, purpose sign up. Wording fixed by Google branding guidelines.
  ///
  /// In en, this message translates to:
  /// **'Sign up with Google'**
  String get googleButtonSignUp;

  /// Title of Shared/Button/Google, purpose continue. Wording fixed by Google branding guidelines.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get googleButtonContinue;

  /// Accessibility value of an action while its operation is running.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get actionLoading;

  /// Accessible name of the Clear button of a text field.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get fieldClear;

  /// Accessible name of the PasswordField visibility toggle while the password is hidden.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get passwordShow;

  /// Accessible name of the PasswordField visibility toggle while the password is shown.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get passwordHide;

  /// Accessible name of the NumberField increment button.
  ///
  /// In en, this message translates to:
  /// **'Increase'**
  String get numberIncrease;

  /// Accessible name of the NumberField decrement button.
  ///
  /// In en, this message translates to:
  /// **'Decrease'**
  String get numberDecrease;

  /// Accessible name of the PhoneField country button.
  ///
  /// In en, this message translates to:
  /// **'Country code'**
  String get phoneCountryCode;

  /// Country name in the country list.
  ///
  /// In en, this message translates to:
  /// **'Kazakhstan'**
  String get countryKazakhstan;

  /// Country name in the country list.
  ///
  /// In en, this message translates to:
  /// **'Russia'**
  String get countryRussia;

  /// Country name in the country list.
  ///
  /// In en, this message translates to:
  /// **'United States'**
  String get countryUnitedStates;

  /// Country name in the country list.
  ///
  /// In en, this message translates to:
  /// **'United Kingdom'**
  String get countryUnitedKingdom;

  /// Character counter of a text field: characters typed / limit.
  ///
  /// In en, this message translates to:
  /// **'{count} / {max}'**
  String fieldCounter(int count, int max);

  /// Accessible name of the Clear button of Shared/SearchBar.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get searchClear;

  /// Accessible name of the remove button of a recent row in Shared/SearchQuickResults.
  ///
  /// In en, this message translates to:
  /// **'Remove from history'**
  String get searchRemoveRecent;

  /// Accessible name of the remove target of Shared/Chip/Input; label is the chip label.
  ///
  /// In en, this message translates to:
  /// **'Remove {label}'**
  String chipRemove(String label);

  /// Position counter of Shared/Gallery in the Carousel layout: current image / number of images.
  ///
  /// In en, this message translates to:
  /// **'{current} of {total}'**
  String galleryCounter(int current, int total);

  /// Accessible name of the back arrow of the Shared/Gallery carousel.
  ///
  /// In en, this message translates to:
  /// **'Previous image'**
  String get galleryPrevious;

  /// Accessible name of the forward arrow of the Shared/Gallery carousel.
  ///
  /// In en, this message translates to:
  /// **'Next image'**
  String get galleryNext;

  /// Accessibility value of Shared/Image when there is no image (Status=Empty).
  ///
  /// In en, this message translates to:
  /// **'No image'**
  String get imageEmpty;

  /// Error message of Shared/Image (Status=Error) when the caller gives none.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load image'**
  String get imageError;

  /// Accessible name of the Close button of Shared/Banner, Desktop/Snackbar, Shared/Popover, Mobile/BottomSheet, Desktop/Dialog and Desktop/Drawer.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get feedbackClose;

  /// Accessible name of the back arrow of the month navigation in Shared/DatePicker and Shared/DateRangePicker.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get pickerPreviousMonth;

  /// Accessible name of the forward arrow of the month navigation in Shared/DatePicker and Shared/DateRangePicker.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get pickerNextMonth;

  /// Accessible name of the month label of Shared/DatePicker, which opens the list of years.
  ///
  /// In en, this message translates to:
  /// **'Choose year'**
  String get pickerChooseYear;

  /// Accessibility hint added to the current date in a calendar grid.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get pickerToday;

  /// Accessibility hint added to the first day of the period in Shared/DateRangePicker.
  ///
  /// In en, this message translates to:
  /// **'Start of period'**
  String get pickerRangeStart;

  /// Accessibility hint added to the last day of the period in Shared/DateRangePicker.
  ///
  /// In en, this message translates to:
  /// **'End of period'**
  String get pickerRangeEnd;

  /// Accessibility hint added to the days between the first and the last day in Shared/DateRangePicker.
  ///
  /// In en, this message translates to:
  /// **'In period'**
  String get pickerInRange;

  /// Accessible name of the hours wheel of Shared/TimePicker.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get timePickerHours;

  /// Accessible name of the minutes wheel of Shared/TimePicker.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get timePickerMinutes;

  /// Label of the image viewer while a photo loads (Status=Loading).
  ///
  /// In en, this message translates to:
  /// **'Loading photo…'**
  String get imageViewerLoading;

  /// Description of the image viewer when a photo cannot be loaded (Status=Error).
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection and open the photo again.'**
  String get imageViewerErrorDescription;

  /// Error under Shared/DateField when the text is not a date; example is a sample date in the format of the mask.
  ///
  /// In en, this message translates to:
  /// **'Enter the date as {example}'**
  String fieldDateInvalid(String example);

  /// Error under Shared/DateField or Shared/DateRangeField when a typed date is outside the allowed dates.
  ///
  /// In en, this message translates to:
  /// **'Choose a date from {first} to {last}'**
  String fieldDateOutOfRange(String first, String last);

  /// Error under Shared/DateRangeField when the text is not a period; example is a sample period in the format of the mask.
  ///
  /// In en, this message translates to:
  /// **'Enter the period as {example}'**
  String fieldDateRangeInvalid(String example);

  /// Error under Shared/DateRangeField when the typed end date is before the start date.
  ///
  /// In en, this message translates to:
  /// **'The end of the period is before its start'**
  String get fieldDateRangeOrder;

  /// Error under Shared/TimeField when the text is not a time; example is a sample time.
  ///
  /// In en, this message translates to:
  /// **'Enter the time as {example}'**
  String fieldTimeInvalid(String example);

  /// Accessible name of the chevron button of an editable Shared/SelectField or Shared/Combobox.
  ///
  /// In en, this message translates to:
  /// **'Show options'**
  String get fieldShowOptions;

  /// Accessible name of the calendar button of Shared/DateField or Shared/DateRangeField.
  ///
  /// In en, this message translates to:
  /// **'Open calendar'**
  String get fieldOpenCalendar;

  /// Accessible name of the clock button of Shared/TimeField.
  ///
  /// In en, this message translates to:
  /// **'Choose time'**
  String get fieldOpenTimePicker;

  /// Announced to screen readers when the list of an editable Shared/Combobox or Shared/SelectField opens or changes; count is the number of rows the list shows.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No results} =1{1 result} other{{count} results}}'**
  String comboboxResults(int count);

  /// Error under Shared/DateField or Shared/DateRangeField when a typed day is within the allowed dates but not selectable.
  ///
  /// In en, this message translates to:
  /// **'This day is not available'**
  String get fieldDateUnavailable;

  /// Error under Shared/TimeField when the typed minutes are not a multiple of the minute step.
  ///
  /// In en, this message translates to:
  /// **'Choose minutes in steps of {step}'**
  String fieldTimeStep(int step);

  /// Visible value of a Shared/RangeSlider and its semantics value: the two formatted values, lowest first.
  ///
  /// In en, this message translates to:
  /// **'{start}–{end}'**
  String rangeValue(String start, String end);

  /// Accessible name of the lower thumb of a Shared/RangeSlider; label is the slider label.
  ///
  /// In en, this message translates to:
  /// **'{label}, minimum'**
  String rangeSliderStart(String label);

  /// Accessible name of the upper thumb of a Shared/RangeSlider; label is the slider label.
  ///
  /// In en, this message translates to:
  /// **'{label}, maximum'**
  String rangeSliderEnd(String label);

  /// Accessible name of one input of a Shared/RangeField: the field label and the input label (for example 'From').
  ///
  /// In en, this message translates to:
  /// **'{label}, {limit}'**
  String rangeFieldInput(String label, String limit);

  /// Error under a Shared/RangeField when the lower limit is greater than the upper limit.
  ///
  /// In en, this message translates to:
  /// **'The minimum must not be greater than the maximum'**
  String get rangeFieldOrder;

  /// Error under a Shared/RangeField when a limit is outside the allowed values.
  ///
  /// In en, this message translates to:
  /// **'Enter a value from {min} to {max}'**
  String rangeFieldBounds(int min, int max);

  /// Error under a Shared/RangeField when a limit text is not a whole number, for example a lone minus sign.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number'**
  String get rangeFieldInvalid;

  /// Accessible name of a Shared/Breadcrumbs path.
  ///
  /// In en, this message translates to:
  /// **'Breadcrumbs'**
  String get breadcrumbsLabel;

  /// Accessible position of one step of a Shared/Stepper.
  ///
  /// In en, this message translates to:
  /// **'Step {index} of {count}'**
  String stepPosition(int index, int count);

  /// Status line under a done step of a Shared/Stepper.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get stepCompleted;

  /// Status line under the current step of a Shared/Stepper.
  ///
  /// In en, this message translates to:
  /// **'Current step'**
  String get stepCurrent;

  /// Status line under the step right after the current step of a Shared/Stepper.
  ///
  /// In en, this message translates to:
  /// **'Next step'**
  String get stepUpcoming;

  /// Status line under the current step of a Shared/Stepper when it has an error.
  ///
  /// In en, this message translates to:
  /// **'Needs fixing'**
  String get stepError;

  /// Text of a Shared/StepIndicator.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {count}'**
  String stepIndicatorText(int current, int count);

  /// Status line under a step of a Shared/Stepper that comes after the next step.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get stepLater;

  /// Accessible name of the '…' in collapsed Shared/Breadcrumbs: how many earlier pages are hidden.
  ///
  /// In en, this message translates to:
  /// **'{count} more'**
  String breadcrumbsCollapsed(int count);

  /// Accessible name of the back button of Mobile/AppBar/Compact.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get appBarBack;

  /// Accessible name of the previous-page button of Mobile/Pagination.
  ///
  /// In en, this message translates to:
  /// **'Previous page'**
  String get paginationPrevious;

  /// Accessible name of the next-page button of Mobile/Pagination.
  ///
  /// In en, this message translates to:
  /// **'Next page'**
  String get paginationNext;

  /// Page label of Mobile/Pagination.
  ///
  /// In en, this message translates to:
  /// **'Page {current} of {count}'**
  String paginationLabel(int current, int count);

  /// Accessible name of the close button of Mobile/AppBar/Compact on a full-screen dialog route.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get appBarClose;

  /// Accessible name of the menu button of Mobile/AppBar/Compact that opens the drawer.
  ///
  /// In en, this message translates to:
  /// **'Open menu'**
  String get appBarMenu;

  /// Accessible name of the select-all checkbox in the Desktop/Table header row.
  ///
  /// In en, this message translates to:
  /// **'Select all rows'**
  String get tableSelectAll;

  /// Accessible name of the row checkbox of Desktop/Table.
  ///
  /// In en, this message translates to:
  /// **'Select row'**
  String get tableSelectRow;

  /// Announced state of the sorted Desktop/Table column header (ascending).
  ///
  /// In en, this message translates to:
  /// **'Sorted ascending'**
  String get tableSortedAscending;

  /// Announced state of the sorted Desktop/Table column header (descending).
  ///
  /// In en, this message translates to:
  /// **'Sorted descending'**
  String get tableSortedDescending;

  /// Accessible name of the close button of the Desktop/Table bulk bar that clears the selected rows.
  ///
  /// In en, this message translates to:
  /// **'Clear selection'**
  String get tableClearSelection;

  /// Announcement while Desktop/Table shows its skeleton rows.
  ///
  /// In en, this message translates to:
  /// **'Loading table'**
  String get tableLoading;

  /// Accessible name of a page-number button of Desktop/Pagination.
  ///
  /// In en, this message translates to:
  /// **'Page {page}'**
  String paginationPage(int page);

  /// Desktop/PageLayout skip link, shown while focused; moves keyboard focus to the main content.
  ///
  /// In en, this message translates to:
  /// **'Skip to main content'**
  String get pageLayoutSkipToContent;

  /// Accessible name of the Desktop/SplitPane resize handle between the two panes.
  ///
  /// In en, this message translates to:
  /// **'Resize panes'**
  String get splitPaneResize;

  /// Accessible name of the resize handle of a Desktop/ResizablePanel.
  ///
  /// In en, this message translates to:
  /// **'Resize {title}'**
  String resizablePanelResize(String title);

  /// Desktop/NavigationRail menu button (icon only): opens a drawer with the full section labels.
  ///
  /// In en, this message translates to:
  /// **'Open menu'**
  String get navigationRailMenu;

  /// Default accessible name of a navigation group (Desktop/NavigationRail) when the caller gives none.
  ///
  /// In en, this message translates to:
  /// **'Navigation'**
  String get navigationLabel;

  /// Placeholder of Shared/DateField: the mask of a typed date with a year; Shared/DateRangeField shows it twice.
  ///
  /// In en, this message translates to:
  /// **'DD.MM.YYYY'**
  String get fieldDatePlaceholder;

  /// Placeholder of a Shared/DateField typed without a year: day and month.
  ///
  /// In en, this message translates to:
  /// **'DD.MM'**
  String get fieldDayMonthPlaceholder;

  /// Placeholder of Shared/TimeField: the mask of a typed 24-hour time.
  ///
  /// In en, this message translates to:
  /// **'HH:MM'**
  String get fieldTimePlaceholder;
}

class _DesignSystemLocalizationsDelegate
    extends LocalizationsDelegate<DesignSystemLocalizations> {
  const _DesignSystemLocalizationsDelegate();

  @override
  Future<DesignSystemLocalizations> load(Locale locale) {
    return SynchronousFuture<DesignSystemLocalizations>(
      lookupDesignSystemLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'kk', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_DesignSystemLocalizationsDelegate old) => false;
}

DesignSystemLocalizations lookupDesignSystemLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return DesignSystemLocalizationsEn();
    case 'kk':
      return DesignSystemLocalizationsKk();
    case 'ru':
      return DesignSystemLocalizationsRu();
  }

  throw FlutterError(
    'DesignSystemLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
