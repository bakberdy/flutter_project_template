import 'package:design_system/src/common/actions/ds_button.dart';
import 'package:design_system/src/common/actions/internal/ds_action_spinner.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Status` of `Shared/ListFooter`.
enum DsListFooterStatus { loadMore, loading, error, end }

/// `Shared/ListFooter`: the end of a paginated or infinite list.
///
/// A column, padding 16, gap 12, filling the width: an Outlined "load
/// more" button, a spinner with a loading text, an error text with an
/// Outlined retry button, or the end-of-results text. The loading and
/// error texts are announced when they appear. Every text comes from the
/// caller.
class DsListFooter extends StatelessWidget {
  /// `Status=Load More`.
  const DsListFooter.loadMore({
    required String label,
    required VoidCallback? onPressed,
    super.key,
  }) : status = DsListFooterStatus.loadMore,
       text = null,
       actionLabel = label,
       onAction = onPressed;

  /// `Status=Loading`.
  const DsListFooter.loading({required String this.text, super.key})
    : status = DsListFooterStatus.loading,
      actionLabel = null,
      onAction = null;

  /// `Status=Error`.
  const DsListFooter.error({
    required String message,
    required String retryLabel,
    required VoidCallback? onRetry,
    super.key,
  }) : status = DsListFooterStatus.error,
       text = message,
       actionLabel = retryLabel,
       onAction = onRetry;

  /// `Status=End`.
  const DsListFooter.end({required String this.text, super.key})
    : status = DsListFooterStatus.end,
      actionLabel = null,
      onAction = null;

  final DsListFooterStatus status;

  /// The loading, error or end text.
  final String? text;

  /// Label of the load-more or retry button.
  final String? actionLabel;

  /// Load more or retry.
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final textTheme = context.dsText;
    final text = this.text;
    final actionLabel = this.actionLabel;

    return Padding(
      padding: const EdgeInsets.all(DsSpacing.spacing16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (status == DsListFooterStatus.loading) ...[
            Center(
              child: SizedBox.square(
                dimension: DsSize.icon,
                child: Center(
                  child: DsActionSpinner(color: scheme.primary),
                ),
              ),
            ),
            const SizedBox(height: DsSpacing.spacing12),
          ],
          if (text != null)
            Semantics(
              liveRegion:
                  status == DsListFooterStatus.loading ||
                  status == DsListFooterStatus.error,
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: status == DsListFooterStatus.error
                    ? textTheme.bodySmall?.copyWith(color: scheme.error)
                    : textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
              ),
            ),
          if (text != null && actionLabel != null)
            const SizedBox(height: DsSpacing.spacing12),
          if (actionLabel != null)
            DsButton(
              label: actionLabel,
              onPressed: onAction,
              type: DsButtonType.outlined,
            ),
        ],
      ),
    );
  }
}
