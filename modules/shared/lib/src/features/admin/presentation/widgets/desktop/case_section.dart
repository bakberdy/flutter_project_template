import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// `Product/Desktop/Moderation/CaseSection`: one titled part of the case
/// view of the Web Admin (admin app only), for example "Reporter" or
/// "Timeline" (BRQ-13 S1 step 3). A heading over its [child], on the page
/// surface with a divider above; sections are never cards inside cards.
///
/// The [title] is a heading for screen readers and the section is one
/// semantics container named by it. The caller writes the title in the
/// interface language.
class CaseSection extends StatelessWidget {
  const CaseSection({
    required this.title,
    required this.child,
    this.trailing,
    this.divider = true,
    super.key,
  }) : assert(title != '', 'A section needs a title');

  final String title;
  final Widget child;

  /// An action or a hint at the end of the heading row.
  final Widget? trailing;

  /// The line above the section; false for the first one under a header or
  /// tabs, which have their own.
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final trailing = this.trailing;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: DsSpacing.spacing12,
        children: [
          if (divider) const DsDivider(),
          Row(
            spacing: DsSpacing.spacing12,
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: ExcludeSemantics(
                    child: Text(
                      title,
                      style: context.dsTextEmphasized.titleMedium.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
          child,
        ],
      ),
    );
  }
}
