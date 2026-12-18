import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// The sample texts and knobs of the search use cases. Sample texts are
/// catalogue content, not app text.
abstract final class SearchKnobs {
  static const String placeholder = 'Search items';
  static const String query = 'order';
  static const String longText =
      'Order number 1024 with a long description that wraps onto a second line';
  static const String recentHeader = 'Recent';
  static const String suggestionsHeader = 'Suggestions';
  static const String clearHistory = 'Clear history';
  static const String showAll = 'Show all results';
  static const String retry = 'Retry search';
  static const String loadingText = 'Searching…';
  static const String emptyTitle = 'No results';
  static const String emptyDescription = 'Try another word.';
  static const String errorTitle = 'Could not load results';
  static const String errorDescription = 'Check the connection and try again.';
  static const String keyboardHint =
      '↑ ↓  Select     Enter  Open     Esc  Close';

  /// The content states of the results, as use-case names.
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

  /// The three sample results with their meta text, short or long.
  static List<DsSearchResult> rows({required bool long}) => [
    DsSearchResult(
      text: long ? longText : 'Order 1024',
      meta: 'Orders',
    ),
    const DsSearchResult(
      text: 'Delivery address',
      icon: DsIcons.mapPin,
      meta: 'Places',
    ),
    const DsSearchResult(
      text: 'Orders list',
      icon: DsIcons.plansOutline,
      meta: 'Category',
    ),
  ];

  /// Whether the keyboard hints show.
  static bool keyboardHints(BuildContext context) =>
      // Widgetbook knob name. hardcoded-ui-text: allow
      context.knobs.boolean(label: 'Show keyboard hints');

  /// The row highlighted by the keyboard.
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

  /// The results of one content state, with every text filled in.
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
