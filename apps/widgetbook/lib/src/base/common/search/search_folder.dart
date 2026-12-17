import 'package:design_system/design_system.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_knobs.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:design_system_widgetbook/src/base/common/search/search_knobs.dart';
import 'package:design_system_widgetbook/src/base/common/search/search_query_host.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Base / Common / Search`: `Shared/SearchBar`, `Shared/SearchQuickResults`
/// `Shared/SearchPanel` and `Shared/SearchHeader` of page `01 — Base · Shared`, one use case per
/// Figma variant (`Interaction` is runtime state), with a container-width
/// and a label-length knob on every use case.
abstract final class SearchFolder {
  static const String name = 'Search';

  static const List<String> families = [
    'SearchBar',
    'SearchQuickResults',
    'SearchPanel',
    'SearchHeader',
  ];

  /// `Shared/SearchBar` variants: `Value`, `Async` and `Availability`.
  static const Map<String, ({bool filled, bool loading, bool enabled})>
  barVariants = {
    'Empty': (filled: false, loading: false, enabled: true),
    'Filled': (filled: true, loading: false, enabled: true),
    'Loading': (filled: true, loading: true, enabled: true),
    'Disabled': (filled: false, loading: false, enabled: false),
  };

  /// `Shared/SearchPanel` variants: `Content` (null is Idle) and
  /// `Availability`.
  static const Map<String, (DsSearchResultsContent?, bool)> panelVariants = {
    'Idle': (null, true),
    'Recent': (DsSearchResultsContent.recent, true),
    'Suggestions': (DsSearchResultsContent.suggestions, true),
    'Loading': (DsSearchResultsContent.loading, true),
    'Empty': (DsSearchResultsContent.empty, true),
    'Error': (DsSearchResultsContent.error, true),
    'Disabled': (null, false),
  };

  static WidgetbookFolder folder() => WidgetbookFolder(
    name: name,
    children: [
      _searchBar(),
      _quickResults(),
      _searchPanel(),
      _searchHeader(),
    ],
  );

  static WidgetbookComponent _searchBar() => WidgetbookComponent(
    name: 'SearchBar',
    useCases: [
      for (final MapEntry(key: variant, value: state) in barVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) {
            final long = SearchKnobs.longRows(context);
            return ActionStage(
              width: ActionKnobs.width(context),
              child: SearchQueryHost(
                initialQuery: state.filled
                    ? (long ? SearchKnobs.longText : SearchKnobs.query)
                    : '',
                builder: (context, controller) => DsSearchBar(
                  placeholder: long
                      ? SearchKnobs.longText
                      : SearchKnobs.placeholder,
                  controller: controller,
                  loading: state.loading,
                  enabled: state.enabled,
                ),
              ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent _quickResults() => WidgetbookComponent(
    name: 'SearchQuickResults',
    useCases: [
      for (final MapEntry(key: variant, value: content)
          in SearchKnobs.contents.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) => ActionStage(
            width: ActionKnobs.width(context),
            child: SearchKnobs.results(
              content,
              longRows: SearchKnobs.longRows(context),
              keyboardHints: SearchKnobs.keyboardHints(context),
              highlighted: SearchKnobs.highlighted(context),
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _searchPanel() => WidgetbookComponent(
    name: 'SearchPanel',
    useCases: [
      for (final MapEntry(key: variant, value: (content, enabled))
          in panelVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) {
            final long = SearchKnobs.longRows(context);
            return ActionStage(
              width: ActionKnobs.width(context),
              child: SearchQueryHost(
                initialQuery:
                    content == null || content == DsSearchResultsContent.recent
                    ? ''
                    : SearchKnobs.query,
                builder: (context, controller) => DsSearchPanel(
                  presentation: SearchKnobs.presentation(context),
                  searchBar: DsSearchBar(
                    placeholder: SearchKnobs.placeholder,
                    controller: controller,
                    enabled: enabled,
                    loading: content == DsSearchResultsContent.loading,
                  ),
                  results: content == null
                      ? null
                      : SearchKnobs.results(content, longRows: long),
                ),
              ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent _searchHeader() => WidgetbookComponent(
    name: 'SearchHeader',
    useCases: [
      WidgetbookUseCase(
        name: 'Default',
        builder: (context) => ActionStage(
          width: ActionKnobs.width(context),
          child: SearchQueryHost(
            initialQuery: '',
            builder: (context, controller) => DsSearchHeader(
              bar: DsSearchBar(
                placeholder: SearchKnobs.placeholder,
                controller: controller,
              ),
              cancelLabel: SearchKnobs.longRows(context)
                  ? SearchKnobs.longText
                  : 'Cancel',
              onCancel: () {},
            ),
          ),
        ),
      ),
    ],
  );
}
