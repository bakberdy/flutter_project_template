import 'package:design_system/src/common/feedback/internal/ds_snackbar_slot_border.dart';
import 'package:design_system/src/common/feedback/internal/ds_snackbar_view.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Tone` of `Mobile/Snackbar` and `Desktop/Snackbar`. The
/// surface stays `Inverse Surface`; the tone shows only in the colour of
/// the icon, the message carries the meaning.
enum DsSnackbarTone {
  /// Icon `Info` in `Inverse On Surface`.
  neutral(DsIcons.info),

  /// Icon `Info` in `Inverse Primary`.
  info(DsIcons.info),

  /// Icon `Check` in `Inverse On Surface`.
  success(DsIcons.check),

  /// Icon `Warning` in `Tertiary Container`.
  warning(DsIcons.warning),

  /// Icon `Error` in `Error Container`.
  error(DsIcons.error);

  const DsSnackbarTone(this.icon);

  /// The Figma `Status Icon` of the tone.
  final DsIcons icon;
}

/// `Mobile/Snackbar` and `Desktop/Snackbar`: a short message about the
/// result of an action, shown through the app's `ScaffoldMessenger` above
/// the nearest `Scaffold`. Without a messenger it does nothing.
///
/// The snackbar lays itself out in the width of the `Scaffold` on every
/// frame: below 840 dp the mobile layout (16 margins, 280–720 wide,
/// centred, no close button), from 840 the desktop layout (344–560 wide at
/// the bottom start, 24 from the edges, close only without an action, the
/// timer pauses under the pointer). It stays 4 s, 6 s with an action, and
/// pauses while focused or pressed; while a screen reader navigates, a
/// snackbar with an action waits and shows Close. Messages of one or two
/// lines keep Figma's 48 / 64; longer ones wrap in full and are never cut.
/// A new snackbar replaces the current one: the current one plays its exit
/// animation and its action and timer stop working. The message is
/// announced as a live region.
abstract final class DsSnackbar {
  /// The dismiss controls of the snackbar on screen in each messenger, so
  /// a replaced one cannot close its successor.
  static final Expando<_SnackbarHandle> _current = Expando();

  /// Shows [message] with an optional text action.
  ///
  /// [showIcon] null shows the tone icon for every tone but neutral.
  /// [showTimer] draws the 2 dp countdown, for undo actions. [onAction]
  /// runs at most once, before the snackbar closes.
  static void show(
    BuildContext context, {
    required String message,
    DsSnackbarTone tone = DsSnackbarTone.neutral,
    String? actionLabel,
    VoidCallback? onAction,
    bool showTimer = false,
    bool? showIcon,
  }) {
    assert(message != '', 'A snackbar needs a message');
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    final transparent = context.dsColors.inverseSurface.withValues(
      alpha: 0,
    );

    _current[messenger]?.closed = true;
    // Plays the exit animation of the current snackbar and drops any
    // queued one, so the new snackbar comes next.
    messenger.clearSnackBars();

    final handle = _SnackbarHandle();
    _current[messenger] = handle;

    final controller = messenger.showSnackBar(
      SnackBar(
        content: DsSnackbarView(
          message: message,
          tone: tone,
          showIcon: showIcon ?? tone != DsSnackbarTone.neutral,
          showTimer: showTimer,
          onDismiss: handle.close,
          actionLabel: actionLabel,
          onAction: () {
            // A replaced or closing snackbar no longer acts.
            if (handle.closed) return;
            handle.close();
            onAction?.call();
          },
        ),
        // The view places and draws the snackbar itself in the full width;
        // the slot border keeps taps beside it going to the screen.
        backgroundColor: transparent,
        elevation: 0,
        padding: EdgeInsets.zero,
        margin: EdgeInsets.zero,
        shape: const DsSnackbarSlotBorder(),
        clipBehavior: Clip.none,
        behavior: SnackBarBehavior.floating,
        showCloseIcon: false,
        persist: true,
      ),
    );
    handle.controller = controller;
    // Swiped away or removed elsewhere: nothing left to close.
    controller.closed.then((_) => handle.closed = true).ignore();
  }

  /// Hides the snackbar on screen, if any.
  static void hide(BuildContext context) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    _current[messenger]?.close();
  }
}

/// Closes one shown snackbar at most once.
class _SnackbarHandle {
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason>? controller;
  bool closed = false;

  void close() {
    if (closed) return;
    closed = true;
    controller?.close();
  }
}
