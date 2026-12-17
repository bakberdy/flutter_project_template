import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/src/common/localization/shared_localization_context_x.dart';
import 'package:shared/src/features/shell/presentation/widgets/desktop/admin_page_title.dart';
import 'package:shared/src/features/shell/presentation/widgets/desktop/section_navigation.dart';

/// `Product/Desktop/AdminPageHeader`: the head of every Web Admin page.
///
/// From top to bottom, all from the page's left edge:
/// - with [onBack] (a page opened from another one) the back action: a
///   chevron and [backLabel], above the title;
/// - the [navigation] between the screens of the section. It is above the
///   title, whose height differs from screen to screen, so it stays in place
///   when the user switches between them;
/// - the [title] (a heading) with the [recordCount], the status [labels], the
///   [description] and a [note] (for example when figures were recalculated);
/// - on the right of them the [actions], all of the Medium size and
///   hugging their labels: Refresh as a text button, then outlined ones,
///   then at most one filled button, last.
///
/// The title row is the one of `DsTableHeader`, so a page with a table
/// and a page without one start at the same place. The page adds no
/// padding: the shell gives the margin. Put 24 between this header and the
/// next block. A title inside the page (one of several tables) is
/// `DsTableHeader.title`.
class AdminPageHeader extends StatelessWidget {
  const AdminPageHeader({
    required this.title,
    this.description,
    this.note,
    this.recordCount,
    this.recordCountLabel,
    this.labels = const [],
    this.actions = const [],
    this.onBack,
    this.backLabel,
    this.navigation,
    this.documentTitle,
    super.key,
  }) : assert(title != '', 'A page needs a title'),
       assert(
         backLabel == null || onBack != null,
         'A back label needs its callback',
       );

  final String title;
  final String? description;
  final String? note;

  /// Records of the page; 0 and null show no badge.
  final int? recordCount;

  /// What the record count means to a screen reader; null reads the number.
  final String? recordCountLabel;

  /// `DsStatusLabel`s of the object the page shows ("Draft",
  /// "Suspended"), after the title; they wrap under a long one.
  final List<Widget> labels;

  final List<Widget> actions;

  /// Goes back to the page this one was opened from; null shows no action.
  final VoidCallback? onBack;

  /// Where [onBack] leads, for example "Moderation queue"; null shows the
  /// shared "Back".
  final String? backLabel;

  final SectionNavigation? navigation;

  /// What the browser tab calls the page; null is [title]. Give it where the
  /// title holds a name a person could be known by (BRQ-13 R17).
  final String? documentTitle;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final text = context.dsText;
    final note = this.note;
    final onBack = this.onBack;
    final navigation = this.navigation;
    return AdminPageTitle(
      title: documentTitle ?? title,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (onBack != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              heightFactor: 1,
              child: DsPressable(
                onPressed: onBack,
                padding: const EdgeInsetsDirectional.only(
                  end: DsSpacing.spacing12,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: DsSpacing.spacing4,
                  children: [
                    DsIcon(DsIcons.arrowBack, color: scheme.primary),
                    Flexible(
                      child: Text(
                        backLabel ?? context.l10n.adminPageBack,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.labelLarge?.copyWith(color: scheme.primary),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (onBack != null) const SizedBox(height: DsSpacing.spacing4),
          if (navigation != null && navigation.isVisible)
            Padding(
              padding: const EdgeInsets.only(bottom: DsSpacing.spacing24),
              child: navigation,
            ),
          DsTableHeader(
            level: DsTableHeaderLevel.page,
            title: title,
            description: description,
            recordCount: recordCount,
            recordCountLabel: recordCountLabel,
            labels: labels,
            actions: actions,
          ),
          if (note != null)
            Padding(
              padding: const EdgeInsets.only(top: DsSpacing.spacing4),
              child: Text(
                note,
                style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ),
        ],
      ),
    );
  }
}
