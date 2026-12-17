import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// The sample texts and knobs of the search use cases, from the Figma
/// defaults of `Shared/SearchBar`, `Shared/SearchQuickResults` and
/// `Shared/SearchPanel`. Sample texts are catalogue content, not app text.
abstract final class SearchKnobs {
  static const String placeholder = 'Найти встречу или место';
  static const String query = 'поход';
  static const String longText =
      'Поход на Кок-Жайлау с ночёвкой в палатках и костром у озера';
  static const String recentHeader = 'Недавние';
  static const String suggestionsHeader = 'Подсказки';
  static const String clearHistory = 'Очистить историю';
  static const String showAll = 'Показать все результаты';
  static const String retry = 'Повторить поиск';
  static const String loadingText = 'Ищем результаты…';
  static const String emptyTitle = 'Ничего не нашли';
  static const String emptyDescription = 'Попробуйте другое слово или место.';
  static const String errorTitle = 'Не удалось загрузить результаты';
  static const String errorDescription = 'Проверьте соединение и повторите.';
  static const String keyboardHint =
      '↑ ↓  Выбор     Enter  Открыть     Esc  Закрыть';

  /// The Figma `Content` names of the results, as use-case names.
  static const Map<String, DsSearchResultsContent> contents = {
    'Recent': DsSearchResultsContent.recent,
    'Suggestions': DsSearchResultsContent.suggestions,
    'Loading': DsSearchResultsContent.loading,
    'Empty': DsSearchResultsContent.empty,
    'Error': DsSearchResultsContent.error,
  };

  /// Whether the rows use the long sample text.
  static bool longRows(BuildContext context) => context.knobs.object.segmented(
    // Widgetbook knob name. hardcoded-ui-text: allow
    label: 'Label length',
    options: const [false, true],
    labelBuilder: (value) => value ? 'Long' : 'Short',
  );

  /// The Figma `Result 1–3` and `Result N Meta`, short or long.
  static List<DsSearchResult> rows({required bool long}) => [
    DsSearchResult(
      text: long ? longText : 'Поход на Кок-Жайлау',
      meta: 'Встречи',
    ),
    const DsSearchResult(
      text: 'Походная тропа Медеу',
      icon: DsIcons.mapPin,
      meta: 'Места',
    ),
    const DsSearchResult(
      text: 'Походы',
      icon: DsIcons.plansOutline,
      meta: 'Категория',
    ),
  ];

  /// Figma `Show Keyboard Hints`.
  static bool keyboardHints(BuildContext context) =>
      // Widgetbook knob name. hardcoded-ui-text: allow
      context.knobs.boolean(label: 'Show keyboard hints');

  /// Figma `Interaction=Focused`: the row highlighted by the keyboard.
  static int? highlighted(BuildContext context) {
    final row = context.knobs.object.segmented(
      // Widgetbook knob name. hardcoded-ui-text: allow
      label: 'Highlighted row',
      options: const [0, 1, 2, 3],
      labelBuilder: (value) => value == 0 ? 'None' : '$value',
    );
    return row == 0 ? null : row - 1;
  }

  static DsSearchPanelPresentation presentation(BuildContext context) =>
      context.knobs.object.segmented(
        // Widgetbook knob name. hardcoded-ui-text: allow
        label: 'Presentation',
        options: DsSearchPanelPresentation.values,
        // Inline shows each variant's results without focusing the bar.
        initialOption: DsSearchPanelPresentation.inline,
        labelBuilder: (value) => value.name,
      );

  /// The results of one Figma `Content`, with every text filled in.
  static DsSearchQuickResults results(
    DsSearchResultsContent content, {
    required bool longRows,
    bool keyboardHints = false,
    int? highlighted,
  }) {
    final recent = content == DsSearchResultsContent.recent;
    return DsSearchQuickResults(
      content: content,
      header: recent ? recentHeader : suggestionsHeader,
      results: rows(long: longRows),
      onSelected: (_) {},
      onRemove: (_) {},
      actionLabel: switch (content) {
        DsSearchResultsContent.recent => clearHistory,
        DsSearchResultsContent.suggestions => showAll,
        DsSearchResultsContent.error => retry,
        _ => null,
      },
      onAction: () {},
      loadingText: loadingText,
      emptyTitle: emptyTitle,
      emptyDescription: emptyDescription,
      errorTitle: errorTitle,
      errorDescription: errorDescription,
      keyboardHint: keyboardHints ? keyboardHint : null,
      highlightedIndex: highlighted,
    );
  }
}
