import 'dart:ui' show lerpDouble;

import 'package:design_system/src/common/display/ds_gallery_image.dart';
import 'package:design_system/src/common/feedback/ds_progress.dart';
import 'package:design_system/src/common/feedback/ds_state_view.dart';
import 'package:design_system/src/common/overlays/internal/ds_overlay_motion.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/extensions/design_system_localization_x.dart';
import 'package:design_system/src/foundation/illustrations/ds_illustration_art.dart';
import 'package:design_system/src/foundation/tokens/ds_motion.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

/// One image of the image viewer, contained in the viewport: pinch to zoom
/// (1× to 4×), a double tap zooms in 2.5× at the tapped point or back out,
/// one finger pans the zoomed image. While the image is not zoomed a
/// one-finger drag is left to the viewer's page view (swipe between
/// images). [onZoomChanged] reports when the image becomes zoomed or not.
///
/// Zoom works only once the image has a frame: `Status=Loading` shows the
/// indeterminate linear progress and "Loading photo…", `Status=Error` a
/// `Shared/StateView` Error with the image's error message (or the
/// design-system one).
class DsImageViewerPage extends StatefulWidget {
  const DsImageViewerPage({
    required this.image,
    required this.errorIllustration,
    required this.onZoomChanged,
    super.key,
  });

  final DsGalleryImage image;

  /// The scene of the error state; supplied by the caller.
  final DsIllustrationArt errorIllustration;
  final ValueChanged<bool> onZoomChanged;

  @override
  State<DsImageViewerPage> createState() => _DsImageViewerPageState();
}

class _DsImageViewerPageState extends State<DsImageViewerPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _zoom = AnimationController(
    vsync: this,
    duration: DsMotion.durationMedium,
  )..addListener(_animate);

  double _scale = 1;
  Offset _offset = Offset.zero;

  // Zoom animation endpoints.
  double _fromScale = 1;
  double _toScale = 1;
  Offset _fromOffset = Offset.zero;
  Offset _toOffset = Offset.zero;

  // Gesture start.
  double _startScale = 1;
  Offset _contentFocal = Offset.zero;
  Offset _tapPosition = Offset.zero;

  /// True once the image shows a frame: zoom is off while loading or failed.
  bool _ready = false;

  bool get _zoomed => _scale > 1;

  @override
  void dispose() {
    _zoom.dispose();
    super.dispose();
  }

  Size get _size => context.size ?? Size.zero;

  /// Keeps the scaled image covering the viewport.
  Offset _clamped(Offset offset, double scale) {
    final size = _size;
    return Offset(
      offset.dx.clamp(size.width * (1 - scale), 0),
      offset.dy.clamp(size.height * (1 - scale), 0),
    );
  }

  void _apply(double scale, Offset offset) {
    final wasZoomed = _zoomed;
    setState(() {
      _scale = scale;
      _offset = _clamped(offset, scale);
    });
    if (wasZoomed != _zoomed) widget.onZoomChanged(_zoomed);
  }

  void _animate() {
    final t = DsMotion.easingStandard.transform(_zoom.value);
    _apply(
      lerpDouble(_fromScale, _toScale, t) ?? _toScale,
      Offset.lerp(_fromOffset, _toOffset, t) ?? _toOffset,
    );
  }

  void _toggleZoom() {
    const zoom = DsSize.imageViewerZoom;
    final scale = _zoomed ? 1.0 : zoom;
    final point = _tapPosition;
    final offset = _zoomed ? Offset.zero : point - point * zoom;
    if (DsOverlayMotion.reduced(context)) {
      _apply(scale, offset);
      return;
    }
    _fromScale = _scale;
    _fromOffset = _offset;
    _toScale = scale;
    _toOffset = _clamped(offset, scale);
    _zoom.forward(from: 0);
  }

  void _onStart(ScaleStartDetails details) {
    _zoom.stop();
    _startScale = _scale;
    _contentFocal = (details.localFocalPoint - _offset) / _scale;
  }

  void _onUpdate(ScaleUpdateDetails details) {
    final scale = (_startScale * details.scale).clamp(
      1.0,
      DsSize.imageViewerMaxZoom,
    );
    _apply(scale, details.localFocalPoint - _contentFocal * scale);
  }

  void _markReady() {
    if (_ready) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_ready) setState(() => _ready = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final image = widget.image;
    final alt = image.alt;
    final ready = _ready;

    final picture = Image(
      image: image.image,
      fit: BoxFit.contain,
      semanticLabel: alt,
      excludeFromSemantics: alt == null,
      frameBuilder: (context, child, frame, synchronous) {
        if (!synchronous && frame == null) return const _Loading();
        _markReady();
        return child;
      },
      errorBuilder: (context, error, stackTrace) => _Error(
        message: image.errorMessage,
        illustration: widget.errorIllustration,
      ),
    );

    return GestureDetector(
      onDoubleTapDown: ready
          ? (details) => _tapPosition = details.localPosition
          : null,
      onDoubleTap: ready ? _toggleZoom : null,
      child: RawGestureDetector(
        gestures: {
          if (ready)
            _ZoomGestureRecognizer:
                GestureRecognizerFactoryWithHandlers<_ZoomGestureRecognizer>(
                  () => _ZoomGestureRecognizer(zoomed: () => _zoomed),
                  (recognizer) => recognizer
                    ..onStart = _onStart
                    ..onUpdate = _onUpdate,
                ),
        },
        child: ClipRect(
          child: Transform(
            transform: Matrix4.identity()
              ..translateByDouble(_offset.dx, _offset.dy, 0, 1)
              ..scaleByDouble(_scale, _scale, 1, 1),
            child: SizedBox.expand(child: picture),
          ),
        ),
      ),
    );
  }
}

/// A scale recognizer that ignores one-finger moves while the image is not
/// zoomed, so the page view wins a swipe; two fingers (pinch) or a zoomed
/// image (pan) are its own.
class _ZoomGestureRecognizer extends ScaleGestureRecognizer {
  _ZoomGestureRecognizer({required this.zoomed});

  final bool Function() zoomed;
  final Set<int> _pointers = {};

  @override
  void addAllowedPointer(PointerDownEvent event) {
    _pointers.add(event.pointer);
    super.addAllowedPointer(event);
  }

  @override
  void handleEvent(PointerEvent event) {
    if (event is PointerUpEvent || event is PointerCancelEvent) {
      _pointers.remove(event.pointer);
    }
    if (event is PointerMoveEvent && _pointers.length < 2 && !zoomed()) {
      return;
    }
    super.handleEvent(event);
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    final label = context.designL10n.imageViewerLoading;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: DsSpacing.spacing16,
        children: [
          DsProgress(semanticLabel: label),
          ExcludeSemantics(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: context.dsText.bodyMedium?.copyWith(
                color: context.dsColors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Error extends StatelessWidget {
  const _Error({required this.message, required this.illustration});

  final String? message;
  final DsIllustrationArt illustration;

  @override
  Widget build(BuildContext context) {
    final l10n = context.designL10n;
    return Center(
      child: SingleChildScrollView(
        child: DsStateView(
          illustration: illustration,
          title: message ?? l10n.imageError,
          description: l10n.imageViewerErrorDescription,
        ),
      ),
    );
  }
}
