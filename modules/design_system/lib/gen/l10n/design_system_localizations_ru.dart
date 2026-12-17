// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'design_system_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class DesignSystemLocalizationsRu extends DesignSystemLocalizations {
  DesignSystemLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String countryDialCodeOption(String dialCode, String countryCode) {
    return '$dialCode ($countryCode)';
  }

  @override
  String get appleButtonSignIn => 'Вход с Apple';

  @override
  String get appleButtonSignUp => 'Регистрация с Apple';

  @override
  String get appleButtonContinue => 'Продолжить с Apple';

  @override
  String get googleButtonSignIn => 'Войти через Google';

  @override
  String get googleButtonSignUp => 'Зарегистрироваться через Google';

  @override
  String get googleButtonContinue => 'Продолжить через Google';

  @override
  String get actionLoading => 'Загрузка';

  @override
  String get fieldClear => 'Очистить';

  @override
  String get passwordShow => 'Показать пароль';

  @override
  String get passwordHide => 'Скрыть пароль';

  @override
  String get numberIncrease => 'Увеличить';

  @override
  String get numberDecrease => 'Уменьшить';

  @override
  String get phoneCountryCode => 'Код страны';

  @override
  String get countryKazakhstan => 'Казахстан';

  @override
  String get countryRussia => 'Россия';

  @override
  String get countryUnitedStates => 'США';

  @override
  String get countryUnitedKingdom => 'Великобритания';

  @override
  String fieldCounter(int count, int max) {
    return '$count / $max';
  }

  @override
  String get searchClear => 'Очистить поиск';

  @override
  String get searchRemoveRecent => 'Удалить из истории';

  @override
  String chipRemove(String label) {
    return 'Удалить: $label';
  }

  @override
  String galleryCounter(int current, int total) {
    return '$current из $total';
  }

  @override
  String get galleryPrevious => 'Предыдущее изображение';

  @override
  String get galleryNext => 'Следующее изображение';

  @override
  String get imageEmpty => 'Нет изображения';

  @override
  String get imageError => 'Не удалось загрузить';

  @override
  String get feedbackClose => 'Закрыть';

  @override
  String get pickerPreviousMonth => 'Предыдущий месяц';

  @override
  String get pickerNextMonth => 'Следующий месяц';

  @override
  String get pickerChooseYear => 'Выбрать год';

  @override
  String get pickerToday => 'Сегодня';

  @override
  String get pickerRangeStart => 'Начало периода';

  @override
  String get pickerRangeEnd => 'Конец периода';

  @override
  String get pickerInRange => 'В периоде';

  @override
  String get timePickerHours => 'Часы';

  @override
  String get timePickerMinutes => 'Минуты';

  @override
  String get imageViewerLoading => 'Загружаем фотографию…';

  @override
  String get imageViewerErrorDescription =>
      'Проверьте подключение к интернету и откройте фотографию ещё раз.';

  @override
  String fieldDateInvalid(String example) {
    return 'Введите дату в формате $example';
  }

  @override
  String fieldDateOutOfRange(String first, String last) {
    return 'Выберите дату с $first по $last';
  }

  @override
  String fieldDateRangeInvalid(String example) {
    return 'Введите период в формате $example';
  }

  @override
  String get fieldDateRangeOrder => 'Конец периода раньше начала';

  @override
  String fieldTimeInvalid(String example) {
    return 'Введите время в формате $example';
  }

  @override
  String get fieldShowOptions => 'Показать варианты';

  @override
  String get fieldOpenCalendar => 'Открыть календарь';

  @override
  String get fieldOpenTimePicker => 'Выбрать время';

  @override
  String comboboxResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count результата',
      many: '$count результатов',
      few: '$count результата',
      one: '$count результат',
      zero: 'Ничего не найдено',
    );
    return '$_temp0';
  }

  @override
  String get fieldDateUnavailable => 'Этот день недоступен';

  @override
  String fieldTimeStep(int step) {
    return 'Выберите минуты с шагом $step';
  }

  @override
  String rangeValue(String start, String end) {
    return '$start–$end';
  }

  @override
  String rangeSliderStart(String label) {
    return '$label, минимум';
  }

  @override
  String rangeSliderEnd(String label) {
    return '$label, максимум';
  }

  @override
  String rangeFieldInput(String label, String limit) {
    return '$label, $limit';
  }

  @override
  String get rangeFieldOrder => 'Минимум не должен превышать максимум';

  @override
  String rangeFieldBounds(int min, int max) {
    return 'Введите значение от $min до $max';
  }

  @override
  String get rangeFieldInvalid => 'Введите целое число';

  @override
  String get breadcrumbsLabel => 'Навигационная цепочка';

  @override
  String stepPosition(int index, int count) {
    return 'Шаг $index из $count';
  }

  @override
  String get stepCompleted => 'Завершено';

  @override
  String get stepCurrent => 'Текущий шаг';

  @override
  String get stepUpcoming => 'Следующий шаг';

  @override
  String get stepError => 'Нужно исправить';

  @override
  String stepIndicatorText(int current, int count) {
    return 'Шаг $current из $count';
  }

  @override
  String get stepLater => 'Предстоит';

  @override
  String breadcrumbsCollapsed(int count) {
    return 'ещё $count';
  }

  @override
  String get appBarBack => 'Назад';

  @override
  String get paginationPrevious => 'Предыдущая страница';

  @override
  String get paginationNext => 'Следующая страница';

  @override
  String paginationLabel(int current, int count) {
    return 'Страница $current из $count';
  }

  @override
  String get appBarClose => 'Закрыть';

  @override
  String get appBarMenu => 'Открыть меню';

  @override
  String get tableSelectAll => 'Выбрать все строки';

  @override
  String get tableSelectRow => 'Выбрать строку';

  @override
  String get tableSortedAscending => 'Сортировка по возрастанию';

  @override
  String get tableSortedDescending => 'Сортировка по убыванию';

  @override
  String get tableClearSelection => 'Снять выделение';

  @override
  String get tableLoading => 'Загрузка таблицы';

  @override
  String paginationPage(int page) {
    return 'Страница $page';
  }

  @override
  String get pageLayoutSkipToContent => 'Перейти к основному содержимому';

  @override
  String get splitPaneResize => 'Изменить размер панелей';

  @override
  String resizablePanelResize(String title) {
    return 'Изменить ширину: $title';
  }

  @override
  String get navigationRailMenu => 'Открыть меню';

  @override
  String get navigationLabel => 'Навигация';

  @override
  String get fieldDatePlaceholder => 'ДД.ММ.ГГГГ';

  @override
  String get fieldDayMonthPlaceholder => 'ДД.ММ';

  @override
  String get fieldTimePlaceholder => 'ЧЧ:ММ';
}
