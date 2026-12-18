import 'package:design_system/src/common/display/ds_avatar.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Visible` of `Shared/AvatarStack`.
enum DsAvatarStackVisible {
  three(3),
  five(5);

  const DsAvatarStackVisible(this.count);

  /// Most avatars shown.
  final int count;
}

/// `Shared/AvatarStack`: up to three or five overlapping Small avatars
/// and an overflow count.
///
/// Shows the first [visible] avatars of [avatars], each overlapping the
/// previous one by 8 (later avatars on top, mirrored in RTL); with fewer
/// people only those show, and none shows nothing. [overflow] is Figma
/// `Overflow`, for example "+3", 4 after the last avatar (Figma lets it
/// overlap the avatar by 8, which hides the glyphs); null or empty hides
/// it. The stack is one image for screen readers, named [semanticLabel]
/// (for example "Aigerim, Sanzhar and 3 more"); without one the avatars
/// are decorative and only the overflow text is read.
class DsAvatarStack extends StatelessWidget {
  const DsAvatarStack({
    required this.avatars,
    this.visible = DsAvatarStackVisible.three,
    this.overflow,
    this.semanticLabel,
    super.key,
  });

  /// The people; each is drawn as a `Size=Small` avatar with
  /// `Show Border`, from its image, name and placeholder icon.
  final List<DsAvatar> avatars;

  final DsAvatarStackVisible visible;

  /// Figma `Overflow`.
  final String? overflow;

  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final shown = avatars.take(visible.count).toList(growable: false);
    if (shown.isEmpty) return const SizedBox.shrink();
    final overflow = this.overflow;
    final semanticLabel = this.semanticLabel;
    final dimension = DsAvatarSize.small.dimension;
    final step = dimension - DsSpacing.spacing8;

    final Widget faces = SizedBox(
      width: dimension + step * (shown.length - 1),
      height: dimension,
      child: Stack(
        children: [
          for (var i = 0; i < shown.length; i++)
            PositionedDirectional(
              start: step * i,
              top: DsSpacing.spacing0,
              width: dimension,
              height: dimension,
              // Figma: Small avatars with Show Border, whatever is given.
              child: DsAvatar(
                size: DsAvatarSize.small,
                image: shown[i].image,
                name: shown[i].name,
                placeholderIcon: shown[i].placeholderIcon,
                showBorder: true,
                excludeFromSemantics: true,
              ),
            ),
        ],
      ),
    );

    final stack = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        faces,
        if (overflow != null && overflow.isNotEmpty) ...[
          const SizedBox(width: DsSpacing.spacing4),
          // Read as text when the stack has no name of its own.
          ExcludeSemantics(
            excluding: semanticLabel != null,
            child: Text(
              overflow,
              maxLines: 1,
              style: context.dsText.labelLarge?.copyWith(
                color: context.dsColors.onSurface,
              ),
            ),
          ),
        ],
      ],
    );

    return semanticLabel == null
        ? stack
        : Semantics(
            image: true,
            label: semanticLabel,
            container: true,
            child: stack,
          );
  }
}
