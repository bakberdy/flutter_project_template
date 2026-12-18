import 'dart:math' as math;

import 'package:design_system/src/common/actions/ds_button.dart';
import 'package:design_system/src/common/feedback/internal/ds_answer_page_announcer.dart';
import 'package:design_system/src/common/feedback/internal/ds_answer_page_status_symbol.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/illustrations/ds_illustration.dart';
import 'package:design_system/src/foundation/illustrations/ds_illustration_art.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Status` of `Shared/AnswerPage`.
enum DsAnswerPageStatus {
  /// The operation succeeded; next step as the primary action.
  success,

  /// The operation or the data failed; retry as the primary action.
  error,

  /// There is nothing yet; creation as the primary action.
  empty,

  /// No connection; retry as the primary action. Not a loss of data.
  offline,

  /// Still working: a turning status symbol, no actions.
  loading,
}

/// `Shared/AnswerPage`: the full-screen result of an operation or state of
/// the data. A state inside a section is `DsStateView`.
///
/// A `Surface` page, padding 24 inside the safe area. The content (max 480
/// wide) is centred in the height above the actions: the [illustration]
/// at 240 × 180 (for [DsAnswerPageStatus.loading] the
/// turning status symbol), then, gap 12 apart, the [title] (`headline/small`
/// `On Surface`, a heading), the [description] (`body/large` `On Surface
/// Variant`) and the optional [details] (`body/small` `On Surface
/// Variant`). The actions (max 480, gap 8) sit at the bottom:
/// `Shared/Button/Primary` and `Shared/Button/Text` Medium across the
/// width. Texts wrap and are never cut; the page scrolls when they do not
/// fit. Loading has no actions and its texts are a polite live region;
/// when the same page then shows a result, the result texts are announced.
/// Meant to fill a screen; in an unbounded height it is as tall as its
/// content.
class DsAnswerPage extends StatelessWidget {
  const DsAnswerPage({
    required this.status,
    required this.title,
    required this.description,
    this.details,
    this.illustration,
    this.primaryActionLabel,
    this.onPrimaryAction,
    this.primaryActionLoading = false,
    this.secondaryActionLabel,
    this.onSecondaryAction,
    super.key,
  }) : assert(
         status != DsAnswerPageStatus.loading ||
             (primaryActionLabel == null &&
                 secondaryActionLabel == null &&
                 illustration == null),
         'Status=Loading has no actions and no illustration',
       ),
       assert(
         status == DsAnswerPageStatus.loading || illustration != null,
         'A result page needs its illustration',
       ),
       assert(
         (primaryActionLabel == null || onPrimaryAction != null) &&
             (secondaryActionLabel == null || onSecondaryAction != null),
         'An action label needs its callback',
       );

  final DsAnswerPageStatus status;

  /// Figma `Title`.
  final String title;

  /// Figma `Description`.
  final String description;

  /// Figma `Details`; null is `Show Details=false`.
  final String? details;

  /// Figma `Illustration`: the scene the caller supplies (the design system
  /// holds none). Required for every status but
  /// [DsAnswerPageStatus.loading], which shows the status symbol and
  /// takes none.
  final DsIllustrationArt? illustration;

  /// Figma `Primary Action`; null hides it. Both labels null is
  /// `Show Actions=false`. A label needs its callback.
  final String? primaryActionLabel;
  final VoidCallback? onPrimaryAction;

  /// The primary action is running (for example a retry): its button shows
  /// its loading state and ignores taps while the page stays as it is.
  final bool primaryActionLoading;

  /// Figma `Secondary Action`; null is `Show Secondary Action=false`.
  final String? secondaryActionLabel;
  final VoidCallback? onSecondaryAction;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final text = context.dsText;
    final loading = status == DsAnswerPageStatus.loading;
    final details = this.details;
    // Null only for loading (asserted above).
    final scene = illustration;
    final primaryLabel = loading ? null : primaryActionLabel;
    final secondaryLabel = loading ? null : secondaryActionLabel;
    final hasActions = primaryLabel != null || secondaryLabel != null;

    final content = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: DsSize.answerPageMaxWidth),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: DsSpacing.spacing24,
        children: [
          Center(
            child: scene == null
                ? const DsAnswerPageStatusSymbol()
                : DsIllustration(scene),
          ),
          DsAnswerPageAnnouncer(
            status: status,
            message: details == null
                ? '$title. $description'
                : '$title. $description. $details',
            child: Semantics(
              container: true,
              liveRegion: loading,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: DsSpacing.spacing12,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      style: text.headlineSmall?.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                  Text(
                    description,
                    textAlign: TextAlign.center,
                    style: text.bodyLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  if (details != null)
                    Text(
                      details,
                      textAlign: TextAlign.center,
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );

    final actions = hasActions
        ? ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: DsSize.answerPageMaxWidth,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: DsSpacing.spacing8,
              children: [
                if (primaryLabel != null)
                  DsButton(
                    label: primaryLabel,
                    onPressed: onPrimaryAction,
                    loading: primaryActionLoading,
                  ),
                if (secondaryLabel != null)
                  DsButton(
                    label: secondaryLabel,
                    onPressed: onSecondaryAction,
                    type: DsButtonType.text,
                  ),
              ],
            ),
          )
        : null;

    // The column is at least as tall as the viewport: `spaceBetween` puts
    // the actions at the bottom and centres the content in the height
    // above them (equal free space over and under it). Taller content
    // scrolls.
    return Material(
      color: scheme.surface,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.all(DsSpacing.spacing24),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                // Unbounded (inside a list): as tall as the content.
                minHeight: constraints.hasBoundedHeight
                    ? math.max(
                        0,
                        constraints.maxHeight - 2 * DsSpacing.spacing24,
                      )
                    : 0,
              ),
              // Full width, so the content and the actions are centred on a
              // screen wider than the page, not pushed to its start.
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SizedBox.shrink(),
                    if (actions == null)
                      content
                    else
                      Padding(
                        padding: const EdgeInsets.only(
                          bottom: DsSpacing.spacing24,
                        ),
                        child: content,
                      ),
                    actions ?? const SizedBox.shrink(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
