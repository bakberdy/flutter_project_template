// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'design_system_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kazakh (`kk`).
class DesignSystemLocalizationsKk extends DesignSystemLocalizations {
  DesignSystemLocalizationsKk([String locale = 'kk']) : super(locale);

  @override
  String countryDialCodeOption(String dialCode, String countryCode) {
    return '$dialCode ($countryCode)';
  }

  @override
  String get appleButtonSignIn => 'Apple арқылы кіру';

  @override
  String get appleButtonSignUp => 'Apple арқылы тіркелу';

  @override
  String get appleButtonContinue => 'Apple арқылы жалғастыру';

  @override
  String get googleButtonSignIn => 'Google арқылы кіру';

  @override
  String get googleButtonSignUp => 'Google арқылы тіркелу';

  @override
  String get googleButtonContinue => 'Google арқылы жалғастыру';

  @override
  String get actionLoading => 'Жүктелуде';

  @override
  String get fieldClear => 'Тазалау';

  @override
  String get passwordShow => 'Құпиясөзді көрсету';

  @override
  String get passwordHide => 'Құпиясөзді жасыру';

  @override
  String get numberIncrease => 'Арттыру';

  @override
  String get numberDecrease => 'Азайту';

  @override
  String get phoneCountryCode => 'Ел коды';

  @override
  String get countryKazakhstan => 'Қазақстан';

  @override
  String get countryRussia => 'Ресей';

  @override
  String get countryUnitedStates => 'АҚШ';

  @override
  String get countryUnitedKingdom => 'Ұлыбритания';

  @override
  String fieldCounter(int count, int max) {
    return '$count / $max';
  }

  @override
  String get searchClear => 'Іздеуді тазарту';

  @override
  String get searchRemoveRecent => 'Тарихтан жою';

  @override
  String chipRemove(String label) {
    return 'Жою: $label';
  }

  @override
  String galleryCounter(int current, int total) {
    return '$total ішінен $current';
  }

  @override
  String get galleryPrevious => 'Алдыңғы сурет';

  @override
  String get galleryNext => 'Келесі сурет';

  @override
  String get imageEmpty => 'Сурет жоқ';

  @override
  String get imageError => 'Жүктеу мүмкін болмады';

  @override
  String get feedbackClose => 'Жабу';

  @override
  String get pickerPreviousMonth => 'Алдыңғы ай';

  @override
  String get pickerNextMonth => 'Келесі ай';

  @override
  String get pickerChooseYear => 'Жылды таңдау';

  @override
  String get pickerToday => 'Бүгін';

  @override
  String get pickerRangeStart => 'Кезеңнің басы';

  @override
  String get pickerRangeEnd => 'Кезеңнің соңы';

  @override
  String get pickerInRange => 'Кезең ішінде';

  @override
  String get timePickerHours => 'Сағат';

  @override
  String get timePickerMinutes => 'Минут';

  @override
  String get imageViewerLoading => 'Фотосурет жүктелуде…';

  @override
  String get imageViewerErrorDescription =>
      'Интернет байланысын тексеріп, фотосуретті қайта ашыңыз.';

  @override
  String fieldDateInvalid(String example) {
    return 'Күнді $example пішімінде енгізіңіз';
  }

  @override
  String fieldDateOutOfRange(String first, String last) {
    return '$first – $last аралығындағы күнді таңдаңыз';
  }

  @override
  String fieldDateRangeInvalid(String example) {
    return 'Кезеңді $example пішімінде енгізіңіз';
  }

  @override
  String get fieldDateRangeOrder => 'Кезеңнің соңы басынан ерте';

  @override
  String fieldTimeInvalid(String example) {
    return 'Уақытты $example пішімінде енгізіңіз';
  }

  @override
  String get fieldShowOptions => 'Нұсқаларды көрсету';

  @override
  String get fieldOpenCalendar => 'Күнтізбені ашу';

  @override
  String get fieldOpenTimePicker => 'Уақытты таңдау';

  @override
  String comboboxResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count нәтиже',
      zero: 'Ештеңе табылмады',
    );
    return '$_temp0';
  }

  @override
  String get fieldDateUnavailable => 'Бұл күн қолжетімсіз';

  @override
  String fieldTimeStep(int step) {
    return 'Минуттарды $step қадаммен таңдаңыз';
  }

  @override
  String rangeValue(String start, String end) {
    return '$start–$end';
  }

  @override
  String rangeSliderStart(String label) {
    return '$label, ең аз';
  }

  @override
  String rangeSliderEnd(String label) {
    return '$label, ең көп';
  }

  @override
  String rangeFieldInput(String label, String limit) {
    return '$label, $limit';
  }

  @override
  String get rangeFieldOrder => 'Ең аз мән ең көп мәннен аспауы керек';

  @override
  String rangeFieldBounds(int min, int max) {
    return '$min–$max аралығындағы мәнді енгізіңіз';
  }

  @override
  String get rangeFieldInvalid => 'Бүтін сан енгізіңіз';

  @override
  String get breadcrumbsLabel => 'Навигация жолы';

  @override
  String stepPosition(int index, int count) {
    return '$count қадамның $index-қадамы';
  }

  @override
  String get stepCompleted => 'Аяқталды';

  @override
  String get stepCurrent => 'Ағымдағы қадам';

  @override
  String get stepUpcoming => 'Келесі қадам';

  @override
  String get stepError => 'Түзету қажет';

  @override
  String stepIndicatorText(int current, int count) {
    return '$count қадамның $current-қадамы';
  }

  @override
  String get stepLater => 'Алда';

  @override
  String breadcrumbsCollapsed(int count) {
    return 'тағы $count';
  }

  @override
  String get appBarBack => 'Артқа';

  @override
  String get paginationPrevious => 'Алдыңғы бет';

  @override
  String get paginationNext => 'Келесі бет';

  @override
  String paginationLabel(int current, int count) {
    return '$count беттің $current-беті';
  }

  @override
  String get appBarClose => 'Жабу';

  @override
  String get appBarMenu => 'Мәзірді ашу';

  @override
  String get tableSelectAll => 'Барлық жолды таңдау';

  @override
  String get tableSelectRow => 'Жолды таңдау';

  @override
  String get tableSortedAscending => 'Өсу ретімен сұрыпталған';

  @override
  String get tableSortedDescending => 'Кему ретімен сұрыпталған';

  @override
  String get tableClearSelection => 'Таңдауды алып тастау';

  @override
  String get tableLoading => 'Кесте жүктелуде';

  @override
  String paginationPage(int page) {
    return '$page-бет';
  }

  @override
  String get pageLayoutSkipToContent => 'Негізгі мазмұнға өту';

  @override
  String get splitPaneResize => 'Панельдердің өлшемін өзгерту';

  @override
  String resizablePanelResize(String title) {
    return 'Енін өзгерту: $title';
  }

  @override
  String get navigationRailMenu => 'Мәзірді ашу';

  @override
  String get navigationLabel => 'Навигация';

  @override
  String get fieldDatePlaceholder => 'КК.АА.ЖЖЖЖ';

  @override
  String get fieldDayMonthPlaceholder => 'КК.АА';

  @override
  String get fieldTimePlaceholder => 'СС:ММ';
}
