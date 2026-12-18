import 'package:design_system/src/common/feedback/internal/ds_shimmer.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:material_ui/material_ui.dart';

/// One bone of a custom `Shared/Skeleton` layout: a `Surface Container
/// Highest` shape (or `Surface Container High` with [raised]) that takes
/// the exact size of the thing it stands in for.
///
/// Size it in one of two ways:
/// - [width] and [height] give it fixed sizes (either may be null where the
///   parent bounds it);
/// - [sizer] is an invisible copy of the real content (a `Text` of the real
///   style, a label, a button), so the bone is as big as the real thing at
///   any text scale. [width] still overrides the sizer's width, for a text
///   line that should be shorter than the column.
///
/// [circle] draws a circle instead of the rounded [radius]. With [shimmer]
/// (the default) a soft band sweeps across the bone; inside a
/// `DsShimmerScope` all bones follow one clock. The bone is decorative
/// and hidden from screen readers: announce the loading state elsewhere.
class DsSkeletonBone extends StatelessWidget {
  const DsSkeletonBone({
    this.width,
    this.height,
    this.sizer,
    this.radius = DsShape.radiusSmall,
    this.circle = false,
    this.raised = false,
    this.paintShare = 1,
    this.shimmer = true,
    super.key,
  });

  final double? width;
  final double? height;

  /// The real content, laid out but not drawn, that sets the bone's size.
  final Widget? sizer;

  final BorderRadius radius;
  final bool circle;

  /// `Surface Container High`, for a block on a `Surface Container
  /// Highest` background, such as a cover.
  final bool raised;

  /// Share (0–1) of the height that is drawn, centred: a text line takes
  /// its whole line height in the layout but draws a slimmer bone, so lines
  /// under each other stay apart.
  final double paintShare;

  /// The optional runtime shimmer.
  final bool shimmer;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final sizer = this.sizer;
    final bone = SizedBox(
      width: width,
      height: height,
      child: Stack(
        children: [
          if (sizer != null)
            Opacity(opacity: 0, child: ExcludeSemantics(child: sizer)),
          Positioned.fill(
            child: FractionallySizedBox(
              heightFactor: paintShare,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: raised
                      ? scheme.surfaceContainerHigh
                      : scheme.surfaceContainerHighest,
                  borderRadius: circle ? null : radius,
                  shape: circle ? BoxShape.circle : BoxShape.rectangle,
                ),
              ),
            ),
          ),
        ],
      ),
    );
    return ExcludeSemantics(child: shimmer ? DsShimmer(child: bone) : bone);
  }
}
