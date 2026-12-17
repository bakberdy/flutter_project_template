import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';

/// Figma copy of `Product/Shared/EventFilterContent` (BRQ-03 S3 groups).
const cityOptions = [
  FilterOption(id: 'almaty', label: 'Алматы'),
  FilterOption(id: 'astana', label: 'Астана'),
];
const interestOptions = [
  FilterOption(id: 'run', label: 'Бег'),
  FilterOption(id: 'hike', label: 'Походы'),
  FilterOption(id: 'board', label: 'Настолки'),
  FilterOption(id: 'yoga', label: 'Йога'),
  FilterOption(id: 'photo', label: 'Фото'),
];
const dateOptions = [
  FilterOption(id: 'today', label: 'Сегодня'),
  FilterOption(id: 'tomorrow', label: 'Завтра'),
  FilterOption(id: 'weekend', label: 'Выходные'),
  FilterOption(id: 'range', label: 'Свои даты'),
];
const languageOptions = [
  FilterOption(id: 'kk', label: 'Қазақша'),
  FilterOption(id: 'ru', label: 'Русский'),
  FilterOption(id: 'en', label: 'English'),
];
const statusOptions = [
  FilterOption(id: 'all', label: 'Все статусы'),
  FilterOption(id: 'active', label: 'Активные'),
  FilterOption(id: 'blocked', label: 'Заблокированные'),
];

/// The event filters with Figma copy; every change is recorded in [log].
EventFilterContent eventFilters({
  List<String>? log,
  String? selectedCityId = 'almaty',
  Set<String> selectedInterestIds = const {'hike'},
  String? selectedDateId = 'today',
  Set<String> selectedLanguageIds = const {'ru'},
  bool freeSeatsOnly = false,
  String? languageHelper = 'Можно выбрать несколько',
  String? freeSeatsDescription = 'Скроем встречи без свободных мест',
  List<FilterOption> cities = cityOptions,
  List<FilterOption> interests = interestOptions,
  List<FilterOption> languages = languageOptions,
}) => EventFilterContent(
  cityTitle: 'Город',
  cityOptions: cities,
  selectedCityId: selectedCityId,
  onCityChanged: (id) => log?.add('city $id'),
  interestsTitle: 'Интересы',
  interestOptions: interests,
  selectedInterestIds: selectedInterestIds,
  onInterestChanged: (id, selected) => log?.add('interest $id $selected'),
  dateTitle: 'Когда',
  dateOptions: dateOptions,
  selectedDateId: selectedDateId,
  onDateChanged: (id) => log?.add('date $id'),
  customDateId: 'range',
  onCustomDateTap: () => log?.add('custom dates'),
  languageTitle: 'Язык встречи',
  languageHelper: languageHelper,
  languageOptions: languages,
  selectedLanguageIds: selectedLanguageIds,
  onLanguageChanged: (id, selected) => log?.add('language $id $selected'),
  freeSeatsTitle: 'Места',
  freeSeatsLabel: 'Только встречи, где есть места',
  freeSeatsDescription: freeSeatsDescription,
  freeSeatsOnly: freeSeatsOnly,
  onFreeSeatsChanged: (value) => log?.add('seats $value'),
);

/// The admin status filter; changes are recorded in [log].
AdminUserFilterContent statusFilter({
  List<String>? log,
  String selected = 'all',
}) => AdminUserFilterContent(
  statusTitle: 'Статус участника',
  statusOptions: statusOptions,
  selectedStatusId: selected,
  onStatusChanged: (id) => log?.add('status $id'),
);

/// Gives a panel the height of a sheet or a side panel.
Widget bounded(Widget child, {double height = 720}) =>
    SizedBox(height: height, child: child);
