import 'dart:math' as math;

import 'package:design_system/src/common/feedback/ds_snackbar.dart';
import 'package:design_system/src/common/feedback/internal/ds_snackbar_action_button.dart';
import 'package:design_system/src/common/feedback/internal/ds_snackbar_close_button.dart';
import 'package:design_system/src/common/feedback/internal/ds_snackbar_layout.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/icons/ds_icon.dart';
import 'package:design_system/src/foundation/tokens/ds_motion.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// The body of the snackbar that `DsSnackbar.show` puts into a full-width
/// Material `SnackBar`.
///
/// It places itself in that width with [DsSnackbarLayout] on every layout,
/// so it follows resizes and the size of the `Scaffold`. `Inverse Surface`, Corner/Medium, `Elevation/3`; the
/// message in `body/medium` `Inverse On Surface`. One or two lines give
/// Figma's 48 / 64; a longer message keeps wrapping instead of being cut,
/// so failure texts are never truncated. The action stays inline while the
/// message keeps at least 160 beside it; otherwise it moves to its own row
/// at the end (`Layout=Stacked`).
///
/// It dismisses itself after 4 s (6 s with an action) unless a screen
/// reader is navigating and there is an action; then it waits and shows
/// Close. The timer pauses while focus is inside it and while it is
/// pressed; [showTimer] draws it as the
/// 2 dp countdown while it counts down.
class DsSnackbarView extends StatefulWidget {
  const DsSnackbarView({
    required this.message,
    required this.tone,
    required this.showIcon,
    required this.showTimer,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final String message;
  final DsSnackbarTone tone;
  final bool showIcon;
  final bool showTimer;

  final String? actionLabel;

  /// Runs once, as the snackbar closes. A replaced or closing snackbar does
  /// not act.
  final VoidCallback? onAction;

  @override
  State<DsSnackbarView> createState() => _DsSnackbarViewState();
}

class _DsSnackbarViewState extends State<DsSnackbarView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _timer = AnimationController(
    vsync: this,
    duration: widget.actionLabel == null
        ? DsMotion.snackbarDuration
        : DsMotion.snackbarDurationWithAction,
  )..addStatusListener(_onTimerStatus);

  bool _autoDismiss = true;
  bool _focused = false;
  bool _pressed = false;

  /// The entry and exit of the `SnackBar` around this view.
  Animation<double>? _presence;

  /// The exit has begun: replaced, dismissed or hidden.
  bool _closing = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final presence = context
        .findAncestorWidgetOfExactType<SnackBar>()
        ?.animation;
    if (presence != _presence) {
      _presence?.removeStatusListener(_onPresence);
      _presence = presence?..addStatusListener(_onPresence);
    }
    final auto =
        !(widget.actionLabel != null &&
            MediaQuery.accessibleNavigationOf(context));
    _autoDismiss = auto;
    _syncTimer();
  }

  @override
  void dispose() {
    _presence?.removeStatusListener(_onPresence);
    _timer.dispose();
    super.dispose();
  }

  void _onPresence(AnimationStatus status) {
    if (status.isForwardOrCompleted) return;
    _closing = true;
    _timer.stop();
  }

  void _onTimerStatus(AnimationStatus status) {
    if (status.isCompleted) _close();
  }

  void _close() {
    if (_closing) return;
    _closing = true;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
  }

  bool get _paused => _focused || _pressed;

  void _syncTimer() {
    if (_closing) {
      _timer.stop();
    } else if (!_autoDismiss) {
      _timer
        ..stop()
        ..value = 0;
    } else if (_paused) {
      _timer.stop();
    } else if (!_timer.isAnimating && !_timer.isCompleted) {
      _timer.forward();
    }
  }

  void _update(VoidCallback change) {
    setState(change);
    _syncTimer();
  }

  void _onAction() {
    if (_closing) return;
    _close();
    widget.onAction?.call();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final layout = DsSnackbarLayout.of(constraints.maxWidth);
      final showClose = !_autoDismiss;
      return Padding(
        padding: EdgeInsetsDirectional.only(
          start: layout.start,
          bottom: layout.bottom,
        ),
        child: Align(
          alignment: AlignmentDirectional.bottomStart,
          child: SizedBox(
            width: layout.width,
            child: Listener(
              onPointerDown: (_) => _update(() => _pressed = true),
              onPointerUp: (_) => _update(() => _pressed = false),
              onPointerCancel: (_) => _update(() => _pressed = false),
              child: Focus(
                canRequestFocus: false,
                skipTraversal: true,
                onFocusChange: (value) => _update(() => _focused = value),
                child: _SnackbarSurface(
                  message: widget.message,
                  tone: widget.tone,
                  showIcon: widget.showIcon,
                  showClose: showClose,
                  actionLabel: widget.actionLabel,
                  onAction: _onAction,
                  onClose: _close,
                  timer: widget.showTimer && _autoDismiss ? _timer : null,
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// The visible snackbar: surface, content and the optional countdown.
class _SnackbarSurface extends StatelessWidget {
  const _SnackbarSurface({
    required this.message,
    required this.tone,
    required this.showIcon,
    required this.showClose,
    required this.onAction,
    required this.onClose,
    required this.timer,
    this.actionLabel,
  });

  final String message;
  final DsSnackbarTone tone;
  final bool showIcon;
  final bool showClose;
  final String? actionLabel;
  final VoidCallback onAction;
  final VoidCallback onClose;

  /// Drives the countdown bar; null draws none.
  final Animation<double>? timer;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final actionLabel = this.actionLabel;
    final timer = this.timer;
    final iconColor = switch (tone) {
      DsSnackbarTone.neutral ||
      DsSnackbarTone.success => scheme.onInverseSurface,
      DsSnackbarTone.info => scheme.inversePrimary,
      DsSnackbarTone.warning => scheme.tertiaryContainer,
      DsSnackbarTone.error => scheme.errorContainer,
    };
    final icon = showIcon ? DsIcon(tone.icon, color: iconColor) : null;
    final text = Padding(
      padding: const EdgeInsets.symmetric(vertical: DsSpacing.spacing12),
      child: Text(
        message,
        style: context.dsText.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
        ),
      ),
    );
    final action = actionLabel == null
        ? null
        : DsSnackbarActionButton(label: actionLabel, onPressed: onAction);
    final close = showClose ? DsSnackbarCloseButton(onPressed: onClose) : null;

    final body = LayoutBuilder(
      builder: (context, constraints) {
        final stacked =
            actionLabel != null &&
            _messageWidth(context, constraints.maxWidth, actionLabel) <
                DsSize.snackbarMessageMinWidth;
        final row = ConstrainedBox(
          constraints: const BoxConstraints(minHeight: DsSize.snackbar),
          child: Row(
            spacing: DsSpacing.spacing12,
            children: [
              ?icon,
              Expanded(child: text),
              if (!stacked) ?action,
              ?close,
            ],
          ),
        );
        return Padding(
          padding: EdgeInsetsDirectional.only(
            start: DsSpacing.spacing16,
            end: DsSpacing.spacing8,
            bottom: stacked ? DsSpacing.spacing4 : 0,
          ),
          child: stacked
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    row,
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: action,
                    ),
                  ],
                )
              : row,
        );
      },
    );

    return DecoratedBox(
      decoration: ShapeDecoration(
        color: scheme.inverseSurface,
        shape: DsShape.shapeMedium,
        shadows: context.dsElevations.level3,
      ),
      child: ClipRRect(
        borderRadius: DsShape.radiusMedium,
        child: Stack(
          children: [
            body,
            if (timer != null)
              Positioned.fill(
                child: Align(
                  alignment: AlignmentDirectional.bottomStart,
                  child: AnimatedBuilder(
                    animation: timer,
                    builder: (context, _) => FractionallySizedBox(
                      widthFactor: 1 - timer.value,
                      child: SizedBox(
                        height: DsSize.snackbarTimer,
                        child: ColoredBox(color: scheme.tertiaryContainer),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Width left to the message on one row with the icon, the action of
  /// [label] and the close button, inside [width].
  double _messageWidth(BuildContext context, double width, String label) {
    final painter = TextPainter(
      text: TextSpan(text: label, style: context.dsText.labelLarge),
      maxLines: 1,
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final actionWidth = math.max(
      DsSize.buttonMinWidth,
      painter.width + 2 * DsSnackbarActionButton.sidePadding,
    );
    painter.dispose();
    return width -
        DsSpacing.spacing16 -
        DsSpacing.spacing8 -
        (showIcon ? DsSize.icon + DsSpacing.spacing12 : 0) -
        (DsSpacing.spacing12 + actionWidth) -
        (showClose ? DsSpacing.spacing12 + DsSize.touchTargetMobile : 0);
  }
}
