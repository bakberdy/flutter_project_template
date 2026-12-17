import 'package:design_system/src/common/actions/ds_button.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:design_system/src/mobile/scaffolds/internal/ds_system_bar_style.dart';
import 'package:material_ui/material_ui.dart';

/// `Mobile/AppBar/Modal` of page `03 — Base · Mobile`, for
/// `Scaffold.appBar` of a modal form.
///
/// 56 high under the top safe area on `Surface` (constant), padding 4,
/// gap 4: a Text `DsButton` [cancelLabel] at the start, the [title]
/// (`title/medium`, one line with an ellipsis) centred across the bar, and
/// a Text `DsButton` [confirmLabel] at the end (Figma `Show Confirm`:
/// null hides it). Cancel calls [onCancel], or `Navigator.maybePop` when it
/// is null. Confirm is disabled while [onConfirm] is null (Figma: until
/// something changes) and shows its spinner while [confirmLoading]; Cancel
/// is disabled while saving, so the form cannot close mid-save. Each button
/// takes at most a third of the bar and ellipsizes a long label, so the
/// title is never covered. The title names the route (as Material's). The
/// bar's text scale stops at 1.2 so it keeps its height.
class DsModalAppBar extends StatelessWidget implements PreferredSizeWidget {
  const DsModalAppBar({
    required this.title,
    required this.cancelLabel,
    this.onCancel,
    this.confirmLabel,
    this.onConfirm,
    this.confirmLoading = false,
    super.key,
  });

  /// Figma `Title`.
  final String title;

  /// Label of the Cancel button («Отмена»).
  final String cancelLabel;

  /// Replaces `Navigator.maybePop` on Cancel.
  final VoidCallback? onCancel;

  /// Label of the Confirm button («Готово», «Сохранить»); null is Figma
  /// `Show Confirm` off.
  final String? confirmLabel;

  /// Null disables Confirm.
  final VoidCallback? onConfirm;

  /// Confirm shows its spinner and ignores taps, Cancel is disabled
  /// (saving).
  final bool confirmLoading;

  @override
  Size get preferredSize => const Size.fromHeight(DsSize.appBarModal);

  @override
  Widget build(BuildContext context) {
    final colors = context.dsColors;
    final confirmLabel = this.confirmLabel;
    return DsSystemBarStyle(
      color: colors.surface,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: DsSize.appBarModal,
          child: Padding(
            padding: const EdgeInsets.all(DsSpacing.spacing4),
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: DsSize.appBarMaxTextScale,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // Each button takes at most a third of the row, so a long
                  // label ellipsizes instead of covering the title.
                  final buttonWidth = BoxConstraints(
                    maxWidth:
                        (constraints.maxWidth - 2 * DsSpacing.spacing4) / 3,
                  );
                  return NavigationToolbar(
                    leading: ConstrainedBox(
                      constraints: buttonWidth,
                      child: DsButton(
                        label: cancelLabel,
                        type: DsButtonType.text,
                        expand: false,
                        onPressed: confirmLoading
                            ? null
                            : onCancel ?? () => Navigator.maybePop(context),
                      ),
                    ),
                    middle: Semantics(
                      header: true,
                      namesRoute: DsSystemBarStyle.namesRoute,
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.dsText.titleMedium?.copyWith(
                          color: colors.onSurface,
                        ),
                      ),
                    ),
                    trailing: confirmLabel == null
                        ? null
                        : ConstrainedBox(
                            constraints: buttonWidth,
                            child: DsButton(
                              label: confirmLabel,
                              type: DsButtonType.text,
                              expand: false,
                              loading: confirmLoading,
                              onPressed: onConfirm,
                            ),
                          ),
                    middleSpacing: DsSpacing.spacing4,
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
