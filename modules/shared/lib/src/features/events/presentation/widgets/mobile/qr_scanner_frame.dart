import 'dart:math' as math;

import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Figma `State` of `Product/Mobile/QRScanner`.
enum QrScannerState {
  /// Looking for a code: the empty viewfinder and the hint.
  scanning,

  /// A code was read and is being checked: `Shared/Progress` in the
  /// viewfinder.
  checking,
}

/// `Product/Mobile/QRScanner`: the viewfinder of the in-app QR check-in
/// (BRQ-06 S1 step 2, R2) over the screen's camera [preview].
///
/// Edge to edge, no corner radius, fills the screen body: the [preview]
/// slot (the feature's camera view; this package holds no camera, no
/// permission request and no decoding) or, without one, an opaque `Scrim`;
/// over it, padding 48 and centred with gap 24: a square viewfinder
/// (Corner/Large, 4 stroke `Inverse On Surface`, at most 344) and the
/// caller's [hint] (`body/large`, `Inverse On Surface`, centred) —
/// «Наведите камеру на QR-код автора встречи» or «Отмечаем участие…». Checking
/// shows a circular `Shared/Progress` in the viewfinder.
///
/// With a preview the area outside the viewfinder is dimmed with `Scrim` at
/// `DsState.scannerScrim`, so the hint stays readable (decision Q3). The
/// colours come from the light theme in both app themes (the progress from
/// the dark one, to stay light on the `Scrim`). The hint is a polite live
/// region, so the move to Checking is announced; the frame and the progress
/// are decorative. The screen keeps the way out (its app bar) and shows the
/// camera-denied state with a settings link itself (BRQ-06 A4).
class QrScannerFrame extends StatelessWidget {
  const QrScannerFrame({
    required this.state,
    required this.hint,
    this.preview,
    super.key,
  }) : assert(hint != '', 'The scanner needs a hint');

  final QrScannerState state;
  final String hint;

  /// The camera view; null draws an opaque `Scrim`.
  final Widget? preview;

  @override
  Widget build(BuildContext context) {
    final preview = this.preview;
    return Theme(
      data: _scannerTheme,
      child: Builder(
        builder: (context) {
          final scheme = context.dsColors;
          return ClipRect(
            child: Stack(
              fit: StackFit.passthrough,
              children: [
                Positioned.fill(
                  child: preview ?? ColoredBox(color: scheme.scrim),
                ),
                Padding(
                  padding: const EdgeInsets.all(DsSpacing.spacing48),
                  child: _Viewfinder(
                    state: state,
                    hint: hint,
                    dimOutside: preview != null,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// The light theme of the scanner in both app themes.
final ThemeData _scannerTheme = DsTheme.light();

/// The dark theme of the progress, light on the `Scrim`.
final ThemeData _progressTheme = DsTheme.dark();

/// The centred square frame and the hint. The frame is as wide as the
/// room allows (at most 344) and, with a height bound, shrinks to leave
/// room for the hint below it; a hint taller than the screen scrolls.
class _Viewfinder extends StatelessWidget {
  const _Viewfinder({
    required this.state,
    required this.hint,
    required this.dimOutside,
  });

  final QrScannerState state;
  final String hint;
  final bool dimOutside;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final style = context.dsText.bodyLarge?.copyWith(
      color: scheme.onInverseSurface,
    );
    final text = Semantics(
      liveRegion: true,
      child: Text(hint, textAlign: TextAlign.center, style: style),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        var side = math.min(constraints.maxWidth, DsSize.qrScannerFrameMax);
        if (!constraints.hasBoundedHeight) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: DsSpacing.spacing24,
              children: [
                _Frame(state: state, side: side, dimOutside: dimOutside),
                text,
              ],
            ),
          );
        }
        // Measured with what `Text` resolves: the merged default style,
        // locale, height behaviour, width basis and text scale.
        final defaults = DefaultTextStyle.of(context);
        final painter = TextPainter(
          text: TextSpan(text: hint, style: defaults.style.merge(style)),
          textAlign: TextAlign.center,
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          locale: Localizations.maybeLocaleOf(context),
          textWidthBasis: defaults.textWidthBasis,
          textHeightBehavior:
              DefaultTextHeightBehavior.maybeOf(context) ??
              defaults.textHeightBehavior,
        )..layout(maxWidth: constraints.maxWidth);
        final hintHeight = painter.height;
        painter.dispose();
        side = math.max(
          0,
          math.min(
            side,
            constraints.maxHeight - DsSpacing.spacing24 - hintHeight,
          ),
        );
        return SingleChildScrollView(
          primary: false,
          // The dim outside the frame reaches past this box; the component
          // clips it to its own bounds.
          clipBehavior: Clip.none,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: DsSpacing.spacing24,
                children: [
                  _Frame(state: state, side: side, dimOutside: dimOutside),
                  text,
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The square viewfinder of [side]; Checking holds the progress.
class _Frame extends StatelessWidget {
  const _Frame({
    required this.state,
    required this.side,
    required this.dimOutside,
  });

  final QrScannerState state;
  final double side;
  final bool dimOutside;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    return SizedBox.square(
      dimension: side,
      child: CustomPaint(
        painter: _FramePainter(
          stroke: scheme.onInverseSurface,
          reach: MediaQuery.sizeOf(context).longestSide,
          dim: dimOutside
              ? scheme.scrim.withValues(alpha: DsState.scannerScrim)
              : null,
        ),
        child: state == QrScannerState.checking
            ? Center(
                child: ExcludeSemantics(
                  child: Theme(
                    data: _progressTheme,
                    child: const DsProgress(
                      type: DsProgressType.circular,
                    ),
                  ),
                ),
              )
            : null,
      ),
    );
  }
}

/// The 4 dp viewfinder stroke (Corner/Large) and, with [dim], the `Scrim`
/// over everything outside it (the component clips it to its bounds).
class _FramePainter extends CustomPainter {
  const _FramePainter({
    required this.stroke,
    required this.reach,
    required this.dim,
  });

  final Color stroke;

  /// How far the dim reaches out of the frame: the longest side of the
  /// window covers any screen around it.
  final double reach;
  final Color? dim;

  @override
  void paint(Canvas canvas, Size size) {
    final frame = DsShape.radiusLarge.toRRect(Offset.zero & size);
    final dim = this.dim;
    if (dim != null) {
      final outside = (Offset.zero & size).inflate(reach);
      canvas.drawPath(
        Path.combine(
          PathOperation.difference,
          Path()..addRect(outside),
          Path()..addRRect(frame),
        ),
        Paint()..color = dim,
      );
    }
    const width = DsSize.qrScannerFrameStroke;
    // Too small for a frame: only the dim (if any) remains.
    if (size.shortestSide <= width) return;
    canvas.drawRRect(
      frame.deflate(width / 2),
      Paint()
        ..color = stroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = width,
    );
  }

  @override
  bool shouldRepaint(_FramePainter oldDelegate) =>
      oldDelegate.stroke != stroke ||
      oldDelegate.reach != reach ||
      oldDelegate.dim != dim;
}
