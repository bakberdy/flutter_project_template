import 'package:design_system/src/common/actions/ds_button.dart';
import 'package:design_system/src/common/actions/ds_icon_button.dart';
import 'package:design_system/src/common/containers/internal/ds_finite_width.dart';
import 'package:design_system/src/common/feedback/ds_progress.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/extensions/design_system_localization_x.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:design_system/src/foundation/tokens/ds_state.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// `Mobile/Pagination` of page `03 — Base · Mobile`: previous / next
/// buttons around the page label.
///
/// Fills its parent's width (408 inside an unbounded row): padding 16,
/// Corner/Medium on `Surface`, a row of a Text `Arrow Back` icon button,
/// the label «Страница 2 из 12» (`label/large`, design-system text) and a
/// Text `Arrow Forward` icon button, spread apart; arrows mirror in RTL.
/// Figma `Position`: Previous is disabled on the first page, Next on the
/// last. Figma `Async=Loading` ([loading]): both buttons disabled and an
/// indeterminate linear progress 12 under the row. Figma
/// `Availability=Disabled` ([enabled] false): buttons disabled, label at
/// 38 %.
///
/// [currentIndex] is 0-based; a tap calls [onChanged] with the new index.
/// While focus is inside, ← / → (mirrored in RTL) go to the previous /
/// next page and Home / End to the first / last; a key that changes
/// nothing is left to the parent. When the focused button turns disabled
/// (the first or last page, loading, disabled), focus moves to the other
/// button, or to the pagination itself (not a Tab stop) when both are
/// disabled, so it never leaves. The label is a live region, so the new
/// page is announced. Out-of-range values assert in debug and are clamped
/// in release.
class DsPagination extends StatefulWidget {
  const DsPagination({
    required this.currentIndex,
    required this.pageCount,
    required this.onChanged,
    this.loading = false,
    this.enabled = true,
    super.key,
  }) : assert(pageCount > 0, 'Pagination needs at least one page'),
       assert(
         currentIndex >= 0 && currentIndex < pageCount,
         'currentIndex must be a page',
       );

  /// The shown page, 0-based.
  final int currentIndex;
  final int pageCount;
  final ValueChanged<int> onChanged;

  /// Figma `Async=Loading`.
  final bool loading;

  /// False is Figma `Availability=Disabled`.
  final bool enabled;

  @override
  State<DsPagination> createState() => _DsPaginationState();
}

class _DsPaginationState extends State<DsPagination> {
  final FocusNode _previous = FocusNode(debugLabel: 'Previous page');
  final FocusNode _next = FocusNode(debugLabel: 'Next page');
  final FocusNode _self = FocusNode(
    debugLabel: 'Pagination',
    skipTraversal: true,
  );

  int get _count => widget.pageCount < 1 ? 1 : widget.pageCount;

  int get _index => widget.currentIndex.clamp(0, _count - 1);

  bool get _active => widget.enabled && !widget.loading;

  bool get _canPrevious => _active && _index > 0;

  bool get _canNext => _active && _index < _count - 1;

  @override
  void didUpdateWidget(DsPagination oldWidget) {
    super.didUpdateWidget(oldWidget);
    final FocusNode? target;
    if (_previous.hasFocus && !_canPrevious) {
      target = _canNext ? _next : _self;
    } else if (_next.hasFocus && !_canNext) {
      target = _canPrevious ? _previous : _self;
    } else {
      target = null;
    }
    // The disabled button drops its focus during this build; take it back
    // once the frame is laid out.
    if (target != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) target?.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _previous.dispose();
    _next.dispose();
    _self.dispose();
    super.dispose();
  }

  /// Calls `onChanged` and reports whether the page changed.
  bool _go(int index) {
    if (!_active || index == _index || index < 0 || index >= _count) {
      return false;
    }
    widget.onChanged(index);
    return true;
  }

  KeyEventResult _onKey(KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final key = event.logicalKey;
    final int? target;
    if (key == LogicalKeyboardKey.arrowLeft) {
      target = _index + (rtl ? 1 : -1);
    } else if (key == LogicalKeyboardKey.arrowRight) {
      target = _index + (rtl ? -1 : 1);
    } else if (key == LogicalKeyboardKey.home) {
      target = 0;
    } else if (key == LogicalKeyboardKey.end) {
      target = _count - 1;
    } else {
      target = null;
    }
    return target != null && _go(target)
        ? KeyEventResult.handled
        : KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.dsColors;
    final l10n = context.designL10n;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final label = colors.onSurface;

    return DsFiniteWidth(
      fallback: DsSize.scaffoldDefaultWidth,
      child: Focus(
        focusNode: _self,
        onKeyEvent: (node, event) => _onKey(event),
        child: Container(
          padding: const EdgeInsets.all(DsSpacing.spacing16),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: DsShape.radiusMedium,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: DsSpacing.spacing12,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                spacing: DsSpacing.spacing8,
                children: [
                  Transform.flip(
                    flipX: rtl,
                    child: DsIconButton(
                      icon: DsIcons.arrowBack,
                      semanticLabel: l10n.paginationPrevious,
                      type: DsButtonType.text,
                      focusNode: _previous,
                      onPressed: _canPrevious ? () => _go(_index - 1) : null,
                    ),
                  ),
                  Flexible(
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        l10n.paginationLabel(_index + 1, _count),
                        textAlign: TextAlign.center,
                        style: context.dsText.labelLarge?.copyWith(
                          color: widget.enabled
                              ? label
                              : label.withValues(
                                  alpha: DsState.disabledContent,
                                ),
                        ),
                      ),
                    ),
                  ),
                  Transform.flip(
                    flipX: rtl,
                    child: DsIconButton(
                      icon: DsIcons.arrowForward,
                      semanticLabel: l10n.paginationNext,
                      type: DsButtonType.text,
                      focusNode: _next,
                      onPressed: _canNext ? () => _go(_index + 1) : null,
                    ),
                  ),
                ],
              ),
              if (widget.loading)
                const SizedBox(
                  height: DsSpacing.spacing4,
                  child: DsProgress(),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
