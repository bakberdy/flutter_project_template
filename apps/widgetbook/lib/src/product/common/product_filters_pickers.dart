import 'package:design_system/design_system.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';
import 'package:shared/ui_mobile.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Product / Common / Filters`: `Product/Shared/EventFilterContent` of
/// page `04 — Product · Shared` (story 15d), one use case per Figma
/// variant, plus the location picker builder and [EventFilterHost] the
/// mobile and desktop folders share. Sample texts are catalogue content in
/// the Figma copy (BRQ copy where the BRQ wins), not app text.
abstract final class ProductFiltersPickers {
  static const List<String> families = [
    'EventFilterContent',
  ];

  /// Mobile: the Figma 440 frame, its 408 content and the narrowest 320.
  static const List<double> mobileWidths = [440, 408, 320];

  /// Desktop picker: Figma 960 and 600, where the search column and the
  /// map stack (below 664 of content).
  static const List<double> pickerWidths = [960, 600];

  /// Height of the stage around a location picker.
  static const double panelHeight = 720;

  static const String cityTitle = 'Город';

  static const String interestsTitle = 'Интересы';

  static const String dateTitle = 'Когда';

  static const String languageTitle = 'Язык встречи';

  static const String languageHelper = 'Можно выбрать несколько';

  static const String seatsTitle = 'Места';

  static const String seatsLabel = 'Только встречи, где есть места';

  static const String seatsDescription = 'Скроем встречи без свободных мест';

  /// Catalogue samples. hardcoded-ui-text: allow
  static const List<FilterOption> cities = [
    // hardcoded-ui-text: allow
    FilterOption(id: 'almaty', label: 'Алматы'),
    // hardcoded-ui-text: allow
    FilterOption(id: 'astana', label: 'Астана'),
  ];

  static const List<FilterOption> interests = [
    // hardcoded-ui-text: allow
    FilterOption(id: 'run', label: 'Бег'),
    // hardcoded-ui-text: allow
    FilterOption(id: 'hike', label: 'Походы'),
    // hardcoded-ui-text: allow
    FilterOption(id: 'board', label: 'Настолки'),
    // hardcoded-ui-text: allow
    FilterOption(id: 'yoga', label: 'Йога'),
    // hardcoded-ui-text: allow
    FilterOption(id: 'photo', label: 'Фото'),
    // hardcoded-ui-text: allow
    FilterOption(id: 'other', label: 'Другое'),
  ];

  static const List<FilterOption> dates = [
    // hardcoded-ui-text: allow
    FilterOption(id: 'today', label: 'Сегодня'),
    // hardcoded-ui-text: allow
    FilterOption(id: 'tomorrow', label: 'Завтра'),
    // hardcoded-ui-text: allow
    FilterOption(id: 'weekend', label: 'Выходные'),
    // hardcoded-ui-text: allow
    FilterOption(id: 'range', label: 'Свои даты'),
  ];

  static const List<FilterOption> languages = [
    // hardcoded-ui-text: allow
    FilterOption(id: 'kk', label: 'Қазақша'),
    // hardcoded-ui-text: allow
    FilterOption(id: 'ru', label: 'Русский'),
    // hardcoded-ui-text: allow
    FilterOption(id: 'en', label: 'English'),
  ];

  static const String pickerTitle = 'Выбрать место';

  static const String visit = 'Место активности';

  static const String meet = 'Точка сбора';

  static const String searchLabel = 'Название или адрес';

  static const String searchPlaceholder = 'Найти место';

  static const String cancel = 'Отмена';

  /// BRQ-04 S7 step 4 «Choose this place».
  static const String choose = 'Выбрать это место';

  static const String selectedLabel = 'Выбранное место';

  static const String visitPlace = 'Көк-Жайлау';

  static const String meetPlace = 'Парковка у Медеу';

  static const String address = 'Алматы, Казахстан';

  static const List<String> visitResults = [
    'Медеу',
    'Иле-Алатауский парк',
    'Парк Первого Президента',
  ];

  static const List<String> meetResults = [
    'Парковка у Медеу',
    'Центральный вход Медеу',
    'Остановка «Медеу»',
  ];

  /// Typed-query matches in the search overlay (addresses), unlike the
  /// browsing list of catalog places under the field.
  static const List<String> addressMatches = [
    'ул. Горная, 548',
    'пр. Достык, 104',
  ];

  /// BRQ-04 A21: the catalog failed; the address search stays.
  static const String errorTitle = 'Не удалось загрузить места';

  static const String errorMessage =
      'Нет соединения с интернетом. Введите адрес в поле поиска.';

  static const String retry = 'Повторить';

  static List<WidgetbookComponent> components() => [
    _eventFilterContent(),
  ];

  static String _variant(Enum value) =>
      value.name[0].toUpperCase() + value.name.substring(1);

  static double _width(BuildContext context, List<double> widths) =>
      context.knobs.object.segmented(
        // Widgetbook knob name. hardcoded-ui-text: allow
        label: 'Container width',
        options: widths,
        initialOption: widths.first,
        labelBuilder: (value) => value.toStringAsFixed(0),
      );

  static WidgetbookComponent _eventFilterContent() => WidgetbookComponent(
    name: 'EventFilterContent',
    useCases: [
      WidgetbookUseCase(
        name: 'Default',
        builder: (context) => ActionStage(
          width: _width(context, mobileWidths),
          child: const EventFilterHost(),
        ),
      ),
    ],
  );

  /// `Product/Mobile/LocationPicker` or, when [desktop],
  /// `Product/Desktop/LocationPicker`: one use case per target and status.
  static WidgetbookComponent locationPicker({required bool desktop}) =>
      WidgetbookComponent(
        name: desktop ? 'DesktopLocationPicker' : 'MobileLocationPicker',
        useCases: [
          for (final target in LocationPickerTarget.values)
            for (final status in LocationPickerStatus.values)
              WidgetbookUseCase(
                name: '${_variant(target)} ${_variant(status)}',
                builder: (context) => ActionStage(
                  width: _width(context, desktop ? pickerWidths : mobileWidths),
                  child: SizedBox(
                    height: panelHeight,
                    child: _PickerHost(
                      key: ValueKey('$desktop $target $status'),
                      desktop: desktop,
                      target: target,
                      status: status,
                    ),
                  ),
                ),
              ),
        ],
      );
}

/// Holds the event filter values so taps change them; shared by the event
/// filter content and the mobile and desktop filter panels.
class EventFilterHost extends StatefulWidget {
  const EventFilterHost({super.key});

  @override
  State<EventFilterHost> createState() => _EventFilterHostState();
}

class _EventFilterHostState extends State<EventFilterHost> {
  String? _city = 'almaty';
  final Set<String> _interests = {'hike'};
  String? _date = 'today';
  final Set<String> _languages = {'ru'};
  bool _seats = false;

  void _toggle(Set<String> set, String id, bool selected) => setState(
    () => selected ? set.add(id) : set.remove(id),
  );

  @override
  Widget build(BuildContext context) => EventFilterContent(
    cityTitle: ProductFiltersPickers.cityTitle,
    cityOptions: ProductFiltersPickers.cities,
    selectedCityId: _city,
    onCityChanged: (id) => setState(() => _city = id),
    interestsTitle: ProductFiltersPickers.interestsTitle,
    interestOptions: ProductFiltersPickers.interests,
    selectedInterestIds: _interests,
    onInterestChanged: (id, selected) => _toggle(_interests, id, selected),
    dateTitle: ProductFiltersPickers.dateTitle,
    dateOptions: ProductFiltersPickers.dates,
    selectedDateId: _date,
    onDateChanged: (id) => setState(() => _date = id),
    // The screen opens `DsDateRangePicker` here; the catalogue selects
    // the option directly.
    customDateId: 'range',
    onCustomDateTap: () => setState(() => _date = 'range'),
    languageTitle: ProductFiltersPickers.languageTitle,
    languageHelper: ProductFiltersPickers.languageHelper,
    languageOptions: ProductFiltersPickers.languages,
    selectedLanguageIds: _languages,
    onLanguageChanged: (id, selected) => _toggle(_languages, id, selected),
    freeSeatsTitle: ProductFiltersPickers.seatsTitle,
    freeSeatsLabel: ProductFiltersPickers.seatsLabel,
    freeSeatsDescription: ProductFiltersPickers.seatsDescription,
    freeSeatsOnly: _seats,
    onFreeSeatsChanged: (value) => setState(() => _seats = value),
  );
}

/// A location picker in its Figma variant; the target chips switch the
/// target and a result tap selects the place.
class _PickerHost extends StatefulWidget {
  const _PickerHost({
    required this.desktop,
    required this.target,
    required this.status,
    super.key,
  });

  final bool desktop;
  final LocationPickerTarget target;
  final LocationPickerStatus status;

  @override
  State<_PickerHost> createState() => _PickerHostState();
}

class _PickerHostState extends State<_PickerHost> {
  late LocationPickerTarget _target = widget.target;
  late LocationPickerStatus _status = widget.status;
  late String? _place = widget.status == LocationPickerStatus.selected
      ? _defaultPlace
      : null;

  String get _defaultPlace => _target == LocationPickerTarget.visit
      ? ProductFiltersPickers.visitPlace
      : ProductFiltersPickers.meetPlace;

  void _select(String place) => setState(() {
    _place = place;
    _status = LocationPickerStatus.selected;
  });

  void _reset() => setState(() {
    _place = null;
    _status = LocationPickerStatus.search;
  });

  @override
  Widget build(BuildContext context) {
    final visit = _target == LocationPickerTarget.visit;
    final place = _place;
    final search = DsCombobox<String>(
      label: ProductFiltersPickers.searchLabel,
      placeholder: ProductFiltersPickers.searchPlaceholder,
      options: [
        for (final address in ProductFiltersPickers.addressMatches)
          DsSelectOption(value: address, label: address),
      ],
      value: place,
      valueLabel: place,
      onChanged: (value) => value == null ? _reset() : _select(value),
    );
    final results = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final result
            in visit
                ? ProductFiltersPickers.visitResults
                : ProductFiltersPickers.meetResults)
          DsSettingsRow(title: result, onTap: () => _select(result)),
      ],
    );
    final error = _status == LocationPickerStatus.error;
    void onTargetChanged(LocationPickerTarget target) => setState(() {
      _target = target;
      _place = null;
      if (!error) _status = LocationPickerStatus.search;
    });
    return widget.desktop
        ? DesktopLocationPicker(
            title: ProductFiltersPickers.pickerTitle,
            target: _target,
            status: _status,
            search: search,
            cancelLabel: ProductFiltersPickers.cancel,
            onCancel: _reset,
            confirmLabel: ProductFiltersPickers.choose,
            onConfirm: () {},
            visitLabel: ProductFiltersPickers.visit,
            meetLabel: ProductFiltersPickers.meet,
            onTargetChanged: onTargetChanged,
            results: results,
            selectedLabel: ProductFiltersPickers.selectedLabel,
            selectedName: place,
            selectedAddress: ProductFiltersPickers.address,
            errorTitle: ProductFiltersPickers.errorTitle,
            errorMessage: ProductFiltersPickers.errorMessage,
            retryLabel: ProductFiltersPickers.retry,
            onRetry: _reset,
          )
        : MobileLocationPicker(
            title: ProductFiltersPickers.pickerTitle,
            target: _target,
            status: _status,
            search: search,
            cancelLabel: ProductFiltersPickers.cancel,
            onCancel: _reset,
            confirmLabel: ProductFiltersPickers.choose,
            onConfirm: () {},
            visitLabel: ProductFiltersPickers.visit,
            meetLabel: ProductFiltersPickers.meet,
            onTargetChanged: onTargetChanged,
            results: results,
            selectedLabel: ProductFiltersPickers.selectedLabel,
            selectedName: place,
            selectedAddress: ProductFiltersPickers.address,
            errorTitle: ProductFiltersPickers.errorTitle,
            errorMessage: ProductFiltersPickers.errorMessage,
            retryLabel: ProductFiltersPickers.retry,
            onRetry: _reset,
          );
  }
}
