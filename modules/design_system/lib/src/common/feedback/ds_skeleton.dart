import 'package:design_system/src/common/containers/internal/ds_finite_width.dart';
import 'package:design_system/src/common/feedback/internal/ds_shimmer.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Type` of `Shared/Skeleton`.
enum DsSkeletonType {
  /// Two 16 dp lines, gap 8, Corner/Small; fills the width.
  text,

  /// A 48 dp circle.
  avatar,

  /// A 128 dp media block (Corner/Large) and two lines of 280 and 208 (at
  /// most the width), gap 8; fills the width.
  card,
}

/// `Shared/Skeleton`: the shape of content that is still loading, in
/// `Surface Container Highest` bones (the card media in `Surface Container
/// High`).
///
/// With [shimmer] a soft band sweeps across the bones; it stops when the
/// platform asks for reduced motion. Wrap a screen of skeletons in a
/// `DsShimmerScope` so their shimmers move together. The skeleton is
/// decorative and hidden from screen readers: announce the loading state
/// elsewhere (for example with `DsProgress`) and replace the skeleton
/// with the content or an error when loading ends. Where the width is
/// unbounded, text and card take 280.
class DsSkeleton extends StatelessWidget {
  const DsSkeleton({
    this.type = DsSkeletonType.text,
    this.shimmer = false,
    super.key,
  });

  final DsSkeletonType type;

  /// The optional runtime shimmer.
  final bool shimmer;

  @override
  Widget build(BuildContext context) {
    final bones = switch (type) {
      DsSkeletonType.text => const _BoundedWidth(child: _TextBones()),
      DsSkeletonType.avatar => const _AvatarBone(),
      DsSkeletonType.card => const _BoundedWidth(child: _CardBones()),
    };
    return ExcludeSemantics(
      child: shimmer ? DsShimmer(child: bones) : bones,
    );
  }
}

/// Fills the width; where it is unbounded, the Figma minimum width.
class _BoundedWidth extends StatelessWidget {
  const _BoundedWidth({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DsFiniteWidth(
    fallback: DsSize.skeletonMinWidth,
    child: SizedBox(width: double.infinity, child: child),
  );
}

class _TextBones extends StatelessWidget {
  const _TextBones();

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    spacing: DsSpacing.spacing8,
    children: [_Bone(), _Bone()],
  );
}

class _CardBones extends StatelessWidget {
  const _CardBones();

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    spacing: DsSpacing.spacing8,
    children: [
      _Bone(
        height: DsSize.skeletonCardMedia,
        radius: DsShape.radiusLarge,
        media: true,
      ),
      _Bone(maxWidth: DsSize.skeletonCardLine),
      _Bone(maxWidth: DsSize.skeletonCardShortLine),
    ],
  );
}

class _AvatarBone extends StatelessWidget {
  const _AvatarBone();

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: DsSize.skeletonAvatar,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: context.dsColors.surfaceContainerHighest,
        shape: BoxShape.circle,
      ),
    ),
  );
}

/// One bone: [height] high, as wide as the parent allows up to [maxWidth].
class _Bone extends StatelessWidget {
  const _Bone({
    this.height = DsSize.skeletonBone,
    this.radius = DsShape.radiusSmall,
    this.maxWidth = double.infinity,
    this.media = false,
  });

  final double height;
  final BorderRadius radius;
  final double maxWidth;

  /// The card media bone, drawn in `Surface Container High`.
  final bool media;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: SizedBox(
        width: double.infinity,
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: media
                ? scheme.surfaceContainerHigh
                : scheme.surfaceContainerHighest,
            borderRadius: radius,
          ),
        ),
      ),
    );
  }
}
