import 'package:design_system/src/common/actions/ds_button.dart';
import 'package:design_system/src/common/actions/ds_icon_button.dart';
import 'package:design_system/src/common/display/ds_gallery_image.dart';
import 'package:design_system/src/common/overlays/internal/ds_dialog_frame.dart';
import 'package:design_system/src/common/overlays/internal/ds_general_route.dart';
import 'package:design_system/src/common/overlays/internal/ds_image_viewer_page.dart';
import 'package:design_system/src/common/overlays/internal/ds_overlay_close_button.dart';
import 'package:design_system/src/common/overlays/internal/ds_overlay_inherit.dart';
import 'package:design_system/src/common/overlays/internal/ds_overlay_motion.dart';
import 'package:design_system/src/common/overlays/internal/ds_overlay_route.dart';
import 'package:design_system/src/common/overlays/internal/ds_overlay_scope.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/extensions/design_system_localization_x.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:design_system/src/foundation/illustrations/ds_illustration_art.dart';
import 'package:design_system/src/foundation/tokens/ds_motion.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:design_system/src/foundation/tokens/ds_state.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// The family of the image viewer: `Mobile/ImageViewer` or
/// `Desktop/ImageViewer`.
enum DsImageViewerType {
  /// Full screen on `Surface`, padding 16, title `title/large`.
  mobile,

  /// A `Surface` panel, Corner/Extra-large, padding 24, title
  /// `headline/small`, at most 1040 wide over a scrim.
  desktop,
}

/// `Mobile/ImageViewer` / `Desktop/ImageViewer`: photos one at a time,
/// gap 16 — the header (optional [title] and Close), the viewport
/// (`Surface Container`, Corner/Medium; the photo contained), the optional
/// caption of the photo and, with more than one photo, the controls (back
/// arrow, the counter "{current} of {total}" in `label/large`, forward
/// arrow).
///
/// Photos are zoomed with a pinch or a double tap and changed with the
/// arrows, the arrow keys or a swipe (while not zoomed); the counter is
/// announced. Each photo shows `Status=Loading` (progress and a label) until
/// it is decoded and `Status=Error` when it fails. Close calls [onClose]
/// (by default it closes the viewer's route). Reduced motion removes the
/// page and zoom animations. With [onMore] and [moreLabel] the header
/// shows "More" before Close; it is called with the viewer's context and
/// the current photo (for example to report it). Open it with
/// [DsImageViewer.show].
class DsImageViewer extends StatefulWidget {
  const DsImageViewer({
    required this.images,
    required this.errorIllustration,
    this.title,
    this.initialIndex = 0,
    this.type = DsImageViewerType.mobile,
    this.onPageChanged,
    this.onClose,
    this.moreLabel,
    this.onMore,
    super.key,
  }) : assert(images.length > 0, 'The viewer needs a photo');

  final List<DsGalleryImage> images;

  /// The scene of the `Shared/StateView` Error a photo that fails to load
  /// shows; the design system holds no illustration, so the caller supplies
  /// it.
  final DsIllustrationArt errorIllustration;

  /// Figma `Title`; null keeps only Close in the header.
  final String? title;

  /// The photo shown first (clamped to the list); read once.
  final int initialIndex;
  final DsImageViewerType type;
  final ValueChanged<int>? onPageChanged;

  /// Null closes the route the viewer is in; with neither a route nor a
  /// callback (inline) Close is hidden.
  final VoidCallback? onClose;

  /// The accessible name of "More"; "More" shows only with [onMore].
  final String? moreLabel;

  /// Called with the viewer's context and the index of the current photo.
  final void Function(BuildContext context, int index)? onMore;

  /// Opens the viewer at [initialIndex] and completes when it is closed
  /// (Close, Escape or back); an empty [images] list opens nothing. Below
  /// 840 dp window width it is full screen, from 840 a panel over a scrim
  /// (a tap on the scrim closes it); the layout follows the window when it
  /// is resized. Focus moves into the viewer and returns to the opener.
  /// It opens on the root navigator by default: a full-screen viewer
  /// covers the app's navigation bar too.
  static Future<void> show(
    BuildContext context, {
    required List<DsGalleryImage> images,
    required DsIllustrationArt errorIllustration,
    String? title,
    int initialIndex = 0,
    bool useRootNavigator = true,
    String? moreLabel,
    void Function(BuildContext context, int index)? onMore,
  }) {
    if (images.isEmpty) return Future<void>.value();
    final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
    final themes = InheritedTheme.capture(
      from: context,
      to: navigator.context,
    );
    return navigator.push<void>(
      DsGeneralRoute<void>(
        // Dismissible (the default): Escape and back close it. The page
        // covers the barrier and draws its own scrim when wide.
        barrierLabel: MaterialLocalizations.of(
          context,
        ).modalBarrierDismissLabel,
        barrierColor: context.dsColors.scrim.withValues(alpha: 0),
        transitionDuration: DsOverlayMotion.duration(context),
        exitDuration: DsOverlayMotion.exitDuration(context),
        transitionBuilder: (context, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
        pageBuilder: (_, _, _) => DsOverlayInherit(
          opener: context,
          themes: themes,
          child: _AdaptiveViewerPage(
            images: images,
            errorIllustration: errorIllustration,
            title: title,
            initialIndex: initialIndex,
            moreLabel: moreLabel,
            onMore: onMore,
          ),
        ),
      ),
    );
  }

  @override
  State<DsImageViewer> createState() => _DsImageViewerState();
}

class _DsImageViewerState extends State<DsImageViewer> {
  late int _index = _clampedIndex(widget.initialIndex);
  late final PageController _pages = PageController(initialPage: _index);

  /// The current image is zoomed: the page view stops scrolling so the
  /// image can pan.
  bool _zoomed = false;

  int _clampedIndex(int index) =>
      widget.images.isEmpty ? 0 : index.clamp(0, widget.images.length - 1);

  @override
  void didUpdateWidget(DsImageViewer oldWidget) {
    super.didUpdateWidget(oldWidget);
    final index = _clampedIndex(_index);
    if (index == _index) return;
    // The list got shorter than the current position.
    _index = index;
    _zoomed = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _pages.hasClients) _pages.jumpToPage(_index);
    });
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _go(int delta) {
    final target = _clampedIndex(_index + delta);
    if (target == _index) return;
    if (DsOverlayMotion.reduced(context)) {
      _pages.jumpToPage(target);
    } else {
      _pages.animateToPage(
        target,
        duration: DsMotion.durationMedium,
        curve: DsMotion.easingStandard,
      );
    }
  }

  void _onPageChanged(int index) {
    setState(() {
      _index = index;
      _zoomed = false;
    });
    widget.onPageChanged?.call(index);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final delta = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowLeft => rtl ? 1 : -1,
      LogicalKeyboardKey.arrowRight => rtl ? -1 : 1,
      _ => 0,
    };
    if (delta == 0) return KeyEventResult.ignored;
    _go(delta);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final text = context.dsText;
    final desktop = widget.type == DsImageViewerType.desktop;
    final images = widget.images;
    if (images.isEmpty) return const SizedBox.shrink();
    final l10n = context.designL10n;
    final title = widget.title;
    final caption = images[_index].caption;
    // Close needs something to do: a callback or the route of `show`.
    final onClose = widget.onClose;
    final route = DsOverlayScope.routeFor(context);
    final closable = onClose != null || route != null;
    final moreLabel = widget.moreLabel;
    final onMore = widget.onMore;
    // The route's name: the title, else the photo's alt, else the counter.
    final name =
        title ??
        images[_index].alt ??
        l10n.galleryCounter(_index + 1, images.length);

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: DsSpacing.spacing16,
      children: [
        Row(
          spacing: DsSpacing.spacing12,
          children: [
            Expanded(
              child: title == null
                  ? const SizedBox.shrink()
                  : Semantics(
                      header: true,
                      child: Text(
                        title,
                        style: (desktop ? text.headlineSmall : text.titleLarge)
                            ?.copyWith(color: scheme.onSurface),
                      ),
                    ),
            ),
            if (moreLabel != null && moreLabel.isNotEmpty && onMore != null)
              DsIconButton(
                icon: DsIcons.moreVert,
                semanticLabel: moreLabel,
                type: DsButtonType.text,
                onPressed: () => onMore(context, _index),
              ),
            if (closable)
              DsOverlayCloseButton(
                onPressed:
                    onClose ?? () => DsOverlayRoute.closeRoute<void>(route),
              )
            else
              // The header keeps its height without Close.
              const SizedBox(height: DsSize.touchTargetMobile),
          ],
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: DsShape.radiusMedium,
            child: ColoredBox(
              color: scheme.surfaceContainer,
              child: PageView.builder(
                controller: _pages,
                // A zoomed image pans instead of swiping.
                physics: _zoomed
                    ? const NeverScrollableScrollPhysics()
                    : const PageScrollPhysics(),
                itemCount: images.length,
                onPageChanged: _onPageChanged,
                itemBuilder: (context, index) => DsImageViewerPage(
                  image: images[index],
                  errorIllustration: widget.errorIllustration,
                  onZoomChanged: (zoomed) {
                    if (index == _index) setState(() => _zoomed = zoomed);
                  },
                ),
              ),
            ),
          ),
        ),
        if (caption != null)
          Text(
            caption,
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
        if (images.length > 1)
          _Controls(
            index: _index,
            total: images.length,
            onPrevious: _index > 0 ? () => _go(-1) : null,
            onNext: _index < images.length - 1 ? () => _go(1) : null,
          ),
      ],
    );

    return DsOverlayClaim(
      child: Focus(
        autofocus: true,
        onKeyEvent: _onKey,
        child: Semantics(
          scopesRoute: true,
          namesRoute: true,
          explicitChildNodes: true,
          label: name,
          // The same widgets in both families, so switching keeps the
          // page view and its position.
          child: Material(
            color: scheme.surface,
            shape: desktop
                ? DsShape.shapeExtraLarge
                : const RoundedRectangleBorder(),
            clipBehavior: Clip.antiAlias,
            child: SafeArea(
              left: !desktop,
              top: !desktop,
              right: !desktop,
              bottom: !desktop,
              child: Padding(
                padding: EdgeInsets.all(
                  desktop ? DsSpacing.spacing24 : DsSpacing.spacing16,
                ),
                child: content,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// `Gallery controls`: back arrow, the counter (`label/large`, centred,
/// announced) and forward arrow, 16 apart.
class _Controls extends StatelessWidget {
  const _Controls({
    required this.index,
    required this.total,
    required this.onPrevious,
    required this.onNext,
  });

  final int index;
  final int total;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = context.designL10n;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Row(
      spacing: DsSpacing.spacing16,
      children: [
        DsIconButton(
          icon: rtl ? DsIcons.arrowForward : DsIcons.arrowBack,
          semanticLabel: l10n.galleryPrevious,
          type: DsButtonType.text,
          onPressed: onPrevious,
        ),
        Expanded(
          child: Semantics(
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
          onPressed: onNext,
        ),
      ],
    );
  }
}

/// The page of [DsImageViewer.show]: picks the family from the current
/// window width (resizing across 840 dp switches it, keeping the viewer's
/// state) and, when wide, draws the scrim that closes the viewer on a tap.
class _AdaptiveViewerPage extends StatefulWidget {
  const _AdaptiveViewerPage({
    required this.images,
    required this.errorIllustration,
    required this.title,
    required this.initialIndex,
    this.moreLabel,
    this.onMore,
  });

  final List<DsGalleryImage> images;
  final DsIllustrationArt errorIllustration;
  final String? title;
  final int initialIndex;
  final String? moreLabel;
  final void Function(BuildContext context, int index)? onMore;

  @override
  State<_AdaptiveViewerPage> createState() => _AdaptiveViewerPageState();
}

class _AdaptiveViewerPageState extends State<_AdaptiveViewerPage> {
  final GlobalKey _viewer = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= DsSize.breakpointExpanded;
    final viewer = DsImageViewer(
      key: _viewer,
      images: widget.images,
      errorIllustration: widget.errorIllustration,
      title: widget.title,
      initialIndex: widget.initialIndex,
      moreLabel: widget.moreLabel,
      onMore: widget.onMore,
      type: wide ? DsImageViewerType.desktop : DsImageViewerType.mobile,
    );
    if (!wide) return viewer;
    void close() => DsOverlayRoute.closeRoute<void>(ModalRoute.of(context));
    return Stack(
      children: [
        Positioned.fill(
          child: Semantics(
            label: MaterialLocalizations.of(context).modalBarrierDismissLabel,
            onTap: close,
            child: GestureDetector(
              onTap: close,
              child: ColoredBox(
                color: context.dsColors.scrim.withValues(
                  alpha: DsState.overlayScrim,
                ),
              ),
            ),
          ),
        ),
        DsDialogFrame(
          minWidth: DsSize.dialogMinWidth,
          maxWidth: DsSize.imageViewerMaxWidth,
          child: viewer,
        ),
      ],
    );
  }
}
