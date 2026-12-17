import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Share of a text line that its bone draws, so stacked lines stay apart.
const double _lineShare = 0.7;

/// The own profile on its first load: bones in the places and at the sizes
/// of `OwnProfileContent` (the header).
///
/// Every text bone is laid out with the real text style, so each block is as
/// high as the loaded one at any text scale; the cover and the avatar ring
/// use the same tokens as the real widgets. It is hidden from screen readers
/// and announced as the loading title instead.
class OwnProfileSkeleton extends StatelessWidget {
  const OwnProfileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: context.l10n.ownProfileLoadingTitle,
      child: const ExcludeSemantics(
        child: DsShimmerScope(child: _HeaderBones()),
      ),
    );
  }
}

/// One line of text of [style]: as high as the real line, [width] wide.
class _TextBone extends StatelessWidget {
  const _TextBone({required this.style, required this.width});

  final TextStyle? style;
  final double width;

  @override
  Widget build(BuildContext context) => DsSkeletonBone(
    width: width,
    paintShare: _lineShare,
    // A no-break space: the line height without any glyph.
    sizer: Text(' ', style: style, maxLines: 1),
  );
}

/// The cover with the avatar ring over its bottom edge, then the name: the
/// layout of `ProfileHeader`.
class _HeaderBones extends StatelessWidget {
  const _HeaderBones();

  @override
  Widget build(BuildContext context) {
    final text = context.dsText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: DsSpacing.spacing12,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final coverHeight =
                constraints.maxWidth / DsSize.profileCoverAspect;
            final overlap = coverHeight * DsSize.profileAvatarOverlapShare;
            return Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DsSkeletonBone(
                      height: coverHeight,
                      radius: BorderRadius.zero,
                    ),
                    SizedBox(height: DsSize.profileAvatarRing - overlap),
                  ],
                ),
                const PositionedDirectional(
                  bottom: 0,
                  start: DsSpacing.spacing16,
                  end: DsSpacing.spacing16,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _AvatarRingBone(),
                      DsSkeletonBone(
                        width: _editButtonWidth,
                        height: DsSize.buttonSmall,
                        radius: DsShape.radiusFull,
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: DsSpacing.spacing16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: DsSpacing.spacing4,
            children: [
              _TextBone(style: text.headlineMedium, width: 220),
            ],
          ),
        ),
      ],
    );
  }
}

/// Width of the Edit button's bone (the real label sets the loaded one).
const double _editButtonWidth = 112;

/// The `Surface` ring and the avatar bone inside it.
class _AvatarRingBone extends StatelessWidget {
  const _AvatarRingBone();

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: DsSize.profileAvatarRing,
    child: DecoratedBox(
      decoration: ShapeDecoration(
        color: context.dsColors.surface,
        shape: const CircleBorder(),
      ),
      child: const Padding(
        padding: EdgeInsets.all(DsSpacing.spacing4),
        child: DsSkeletonBone(circle: true),
      ),
    ),
  );
}
