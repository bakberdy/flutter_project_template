import 'dart:ui' show SemanticsRole;

import 'package:design_system/src/common/actions/ds_button.dart';
import 'package:design_system/src/common/search/ds_search_result.dart';
import 'package:design_system/src/common/search/internal/ds_search_feedback.dart';
import 'package:design_system/src/common/search/internal/ds_search_panel_scope.dart';
import 'package:design_system/src/common/search/internal/ds_search_result_row.dart';
import 'package:design_system/src/common/search/internal/ds_search_root.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Content` of `Shared/SearchQuickResults`.
enum DsSearchResultsContent {
  /// Recent searches: clock icon and a remove button per row; the action is
  /// "clear history".
  recent,

  /// Suggestions: the caller's icon and a meta label per row; the action is
  /// "show all results".
  suggestions,

  /// Results are on their way: the header and a loading text.
  loading,

  /// Nothing found: icon, title and description.
  empty,

  /// Results failed to load: icon, title, description and a retry action.
  error;

  /// Whether this content lists rows.
  bool get listsRows => this == recent || this == suggestions;
}

/// `Shared/SearchQuickResults` of page `01 — Base · Shared`: the list under
/// the search field, the same on desktop and mobile.
///
/// Fills the width of its parent and hugs its height: a
/// `Surface Container Low` block with a 1 dp `Outline Variant` stroke,
/// Corner/Large 16, padding 8, gap 4. The optional [header]
/// (`label/large`, padding 8) is followed by the [results] rows, at least
/// 48 high, and the optional full-width text action ([actionLabel],
/// [onAction]): "clear history" for recent searches, "show all results" for
/// suggestions, "retry" for an error. Every text comes from the caller.
///
/// [highlightedIndex] is the row chosen with the keyboard (Figma
/// `Interaction=Focused`); inside `DsSearchPanel` the panel sets it.
///
/// Semantics: the rows are a list, each row a selectable item with its text
/// and meta, the highlighted one selected; loading, empty and error are
/// announced as live regions.
class DsSearchQuickResults extends StatelessWidget {
  const DsSearchQuickResults({
    required this.content,
    this.header,
    this.results = const [],
    this.onSelected,
    this.onRemove,
    this.actionLabel,
    this.onAction,
    this.loadingText,
    this.emptyTitle,
    this.emptyDescription,
    this.errorTitle,
    this.errorDescription,
    this.keyboardHint,
    this.highlightedIndex,
    super.key,
  }) : assert(
         content != DsSearchResultsContent.loading ||
             (loadingText != null && loadingText != ''),
         'Loading needs a loadingText',
       ),
       assert(
         content != DsSearchResultsContent.empty ||
             (emptyTitle != null && emptyTitle != ''),
         'Empty needs an emptyTitle',
       ),
       assert(
         content != DsSearchResultsContent.error ||
             (errorTitle != null && errorTitle != ''),
         'Error needs an errorTitle',
       ),
       assert(actionLabel != '' && header != '', 'Texts must not be empty');

  /// Figma `Content`.
  final DsSearchResultsContent content;

  /// Figma `Header`, for example "Recent" or "Suggestions"; shown above the
  /// rows and while loading.
  final String? header;

  /// Figma `Result 1…` and `Result N Meta`, for recent and suggestions.
  final List<DsSearchResult> results;

  /// Called when a row is tapped or chosen with Enter.
  final ValueChanged<DsSearchResult>? onSelected;

  /// Called when the remove button of a recent row is tapped; null hides
  /// the remove buttons.
  final ValueChanged<DsSearchResult>? onRemove;

  /// Label of the text action at the end; null hides it.
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Figma `Loading Text`.
  final String? loadingText;

  /// Figma `Empty Title` and `Empty Description`.
  final String? emptyTitle;
  final String? emptyDescription;

  /// Figma `Error Title` and `Error Description`.
  final String? errorTitle;
  final String? errorDescription;

  /// Figma `Keyboard Hint` (`Show Keyboard Hints`, desktop only); null hides
  /// it.
  final String? keyboardHint;

  /// Index into [results] of the row highlighted by the keyboard. Leave it
  /// null inside `DsSearchPanel`, which highlights rows itself.
  final int? highlightedIndex;

  @override
  Widget build(BuildContext context) {
    // Checked here: a const constructor cannot read the list.
    assert(
      !content.listsRows || results.isNotEmpty,
      'Recent and suggestions need at least one result; show Empty instead',
    );
    final colors = context.dsColors;
    final text = context.dsText;
    // Inside a panel its keyboard highlight wins, so the row shown and the
    // row Enter selects are the same.
    final scope = DsSearchPanelScope.maybeOf(context);
    final highlighted = scope != null ? scope.highlight : highlightedIndex;
    final header = this.header;
    final actionLabel = this.actionLabel;
    final keyboardHint = this.keyboardHint;
    final onSelected = this.onSelected;
    final onRemove = this.onRemove;
    final recent = content == DsSearchResultsContent.recent;
    final listed = content.listsRows;

    return DsSearchRoot(
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: colors.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: DsShape.radiusLarge,
            side: BorderSide(
              color: colors.outlineVariant,
              // The token decides the width, not Flutter's default.
              // ignore: avoid_redundant_argument_values
              width: DsSize.strokeDefault,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(DsSpacing.spacing8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: DsSpacing.spacing4,
            children: [
              if (header != null &&
                  (listed || content == DsSearchResultsContent.loading))
                Padding(
                  padding: const EdgeInsets.all(DsSpacing.spacing8),
                  child: Semantics(
                    header: true,
                    child: Text(
                      header,
                      style: text.labelLarge?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              if (listed && results.isNotEmpty)
                Semantics(
                  container: true,
                  explicitChildNodes: true,
                  role: SemanticsRole.list,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: DsSpacing.spacing4,
                    children: [
                      for (final (index, result) in results.indexed)
                        DsSearchResultRow(
                          result: result,
                          icon: recent ? DsIcons.clock : result.icon,
                          showMeta: !recent,
                          highlighted: index == highlighted,
                          onSelected: onSelected == null
                              ? null
                              : () => onSelected(result),
                          onRemove: recent && onRemove != null
                              ? () => onRemove(result)
                              : null,
                        ),
                    ],
                  ),
                ),
              if (content == DsSearchResultsContent.loading)
                Semantics(
                  container: true,
                  liveRegion: true,
                  child: Text(
                    loadingText ?? '',
                    style: text.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              if (content == DsSearchResultsContent.empty)
                DsSearchFeedback(
                  icon: DsIcons.search,
                  title: emptyTitle ?? '',
                  description: emptyDescription,
                ),
              if (content == DsSearchResultsContent.error)
                DsSearchFeedback(
                  icon: DsIcons.error,
                  title: errorTitle ?? '',
                  description: errorDescription,
                  actionLabel: actionLabel,
                  onAction: onAction,
                ),
              if (listed && actionLabel != null)
                DsButton(
                  label: actionLabel,
                  type: DsButtonType.text,
                  onPressed: onAction,
                ),
              if (listed && keyboardHint != null)
                ExcludeSemantics(
                  child: Text(
                    keyboardHint,
                    style: text.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
