import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Share of a text line that its bone draws, so stacked lines stay apart.
const double _lineShare = 0.7;

/// The own profile on its first load: bones in the places and at the sizes
/// of `AccountHeader`.
///
/// Every text bone is laid out with the real text style, so each block is as
/// high as the loaded one at any text scale. It is hidden from screen readers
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
    sizer: Text(' ', style: style, maxLines: 1),
  );
}

class _HeaderBones extends StatelessWidget {
  const _HeaderBones();

  @override
  Widget build(BuildContext context) {
    final text = context.dsText;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: DsSpacing.spacing16,
        vertical: DsSpacing.spacing24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: DsSpacing.spacing8,
        children: [
          const SizedBox.square(
            dimension: DsSize.avatar80,
            child: DsSkeletonBone(circle: true),
          ),
          _TextBone(style: text.headlineSmall, width: 180),
          _TextBone(style: text.bodyMedium, width: 120),
          DsSkeletonBone(
            width: _buttonWidth,
            radius: DsShape.radiusFull,
            // As high as the real button: its label grows with the text size.
            sizer: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: DsSize.buttonSmall),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: DsSpacing.spacing8,
                ),
                child: Text(' ', style: text.labelLarge, maxLines: 1),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Width of the change-photo button's bone (the real label sets the loaded
/// one).
const double _buttonWidth = 128;
