import 'dart:async';

import 'package:design_system/src/common/actions/ds_button.dart';
import 'package:design_system/src/common/actions/ds_icon_button.dart';
import 'package:design_system/src/common/display/ds_gallery_image.dart';
import 'package:design_system/src/common/display/internal/ds_gallery_tile.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/extensions/design_system_localization_x.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:design_system/src/foundation/tokens/ds_motion.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// `Layout=Carousel` of `Shared/Gallery`: one photo at a time, moved by
/// swipe, by the arrows of `Photo navigation` or by the arrow keys, with
/// the "{current} of {total}" counter announced on every move. A single
/// photo shows no navigation. [initialIndex] is read once, when the
/// carousel is created.
class DsGalleryCarousel extends StatefulWidget {
  const DsGalleryCarousel({
    required this.photos,
    this.initialIndex = 0,
    this.onImageTap,
    this.onPageChanged,
    super.key,
  });

  final List<DsGalleryImage> photos;
  final int initialIndex;
  final ValueChanged<int>? onImageTap;
  final ValueChanged<int>? onPageChanged;

  @override
  State<DsGalleryCarousel> createState() => _DsGalleryCarouselState();
}

class _DsGalleryCarouselState extends State<DsGalleryCarousel> {
  // `initialIndex` is read once, when the carousel is created.
  late int _index = _clamp(widget.initialIndex);
  late final PageController _controller = PageController(initialPage: _index);

  /// The page a running arrow move is heading to; quick presses step on
  /// from it instead of from the page passed mid-animation.
  int? _target;

  bool _pageFocused = false;

  int _clamp(int index) =>
      widget.photos.isEmpty ? 0 : index.clamp(0, widget.photos.length - 1);

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addHighlightModeListener(_onHighlightMode);
  }

  @override
  void didUpdateWidget(DsGalleryCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    final clamped = _clamp(_index);
    if (clamped == _index) return;
    _index = clamped;
    _target = null;
    // Jumping now would report a page change during build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _controller.hasClients) _controller.jumpToPage(_index);
    });
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(_onHighlightMode);
    _controller.dispose();
    super.dispose();
  }

  void _onHighlightMode(FocusHighlightMode mode) {
    if (_pageFocused) setState(() {});
  }

  void _onPageFocusChange(bool focused) =>
      setState(() => _pageFocused = focused);

  void _onPageChanged(int index) {
    setState(() => _index = index);
    widget.onPageChanged?.call(index);
  }

  /// Moves [delta] photos; false when there is nowhere to move.
  bool _moveBy(int delta) {
    final from = _target ?? _index;
    final target = _clamp(from + delta);
    if (target == from || !_controller.hasClients) return false;
    if (MediaQuery.disableAnimationsOf(context)) {
      _target = null;
      _controller.jumpToPage(target);
      return true;
    }
    _target = target;
    unawaited(
      _controller
          .animateToPage(
            target,
            duration: DsMotion.durationMedium,
            curve: DsMotion.easingStandard,
          )
          .whenComplete(() {
            if (_target == target) _target = null;
          }),
    );
    return true;
  }

  void _previous() => _moveBy(-1);
  void _next() => _moveBy(1);

  /// Arrow keys move the carousel (mirrored in RTL); a key that would not
  /// change the page is left to the ancestors.
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final delta = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowLeft => rtl ? 1 : -1,
      LogicalKeyboardKey.arrowRight => rtl ? -1 : 1,
      _ => 0,
    };
    if (delta == 0) return KeyEventResult.ignored;
    return _moveBy(delta) ? KeyEventResult.handled : KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final photos = widget.photos;
    final onImageTap = widget.onImageTap;
    final l10n = context.designL10n;
    final focusable = onImageTap == null && photos.length > 1;
    final showRing =
        focusable &&
        _pageFocused &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: _onKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: DsSpacing.spacing12,
        children: [
          // Without tappable photos the page itself takes keyboard focus,
          // so the arrow keys still reach the carousel.
          Focus(
            canRequestFocus: focusable,
            skipTraversal: !focusable,
            onFocusChange: _onPageFocusChange,
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: showRing
                  ? ShapeDecoration(
                      shape: DsShape.shapeLarge.copyWith(
                        side: context.dsElevations.focusIndicator.copyWith(
                          color: context.dsColors.primary,
                        ),
                      ),
                    )
                  : const BoxDecoration(),
              child: SizedBox(
                height: DsSize.galleryCarouselImage,
                child: PageView.builder(
                  controller: _controller,
                  itemCount: photos.length,
                  onPageChanged: _onPageChanged,
                  itemBuilder: (context, index) => DsGalleryTile(
                    photo: photos[index],
                    height: DsSize.galleryCarouselImage,
                    fallbackLabel: l10n.galleryCounter(
                      index + 1,
                      photos.length,
                    ),
                    onTap: onImageTap == null ? null : () => onImageTap(index),
                  ),
                ),
              ),
            ),
          ),
          if (photos.length > 1)
            _Navigation(
              index: _index,
              total: photos.length,
              onPrevious: _previous,
              onNext: _next,
            ),
        ],
      ),
    );
  }
}

/// `Photo navigation`: back arrow, the centred counter in `label/large`
/// `On Surface`, forward arrow, gap 8. The arrows are 48 dp icon buttons.
class _Navigation extends StatelessWidget {
  const _Navigation({
    required this.index,
    required this.total,
    required this.onPrevious,
    required this.onNext,
  });

  final int index;
  final int total;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = context.designL10n;
    // `DsIcon` does not mirror; in RTL the start arrow points right.
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Row(
      spacing: DsSpacing.spacing8,
      children: [
        DsIconButton(
          icon: rtl ? DsIcons.arrowForward : DsIcons.arrowBack,
          semanticLabel: l10n.galleryPrevious,
          type: DsButtonType.text,
          onPressed: index > 0 ? onPrevious : null,
        ),
        Expanded(
          child: Semantics(
            container: true,
            liveRegion: true,
            child: Text(
              l10n.galleryCounter(index + 1, total),
              textAlign: TextAlign.center,
              style: context.dsText.labelLarge?.copyWith(
                color: context.dsColors.onSurface,
              ),
            ),
          ),
        ),
        DsIconButton(
          icon: rtl ? DsIcons.arrowBack : DsIcons.arrowForward,
          semanticLabel: l10n.galleryNext,
          type: DsButtonType.text,
          onPressed: index < total - 1 ? onNext : null,
        ),
      ],
    );
  }
}
