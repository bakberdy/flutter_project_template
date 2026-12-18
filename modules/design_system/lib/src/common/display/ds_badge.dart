import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Type` of `Shared/Badge`.
enum DsBadgeType { dot, count }

/// Figma property `Size` of `Shared/Badge`: Dot 6 / 8, Count at least
/// 16 / 24.
enum DsBadgeSize { small, medium }

/// Figma property `Tone` of `Shared/Badge`.
enum DsBadgeTone { neutral, brand, error }

/// `Shared/Badge`: a small non-interactive notification dot or count.
///
/// A count of 0 or less hides the badge; above [maxCount] it shows
/// "99+". The badge adds its count (or, for a dot, [semanticLabel]) to the
/// label of the parent it sits in; give [semanticLabel] the full meaning,
/// for example "123 unread messages", when the visible count is capped.
/// A dot without [semanticLabel] is decorative.
class DsBadge extends StatelessWidget {
  /// `Type=Dot`.
  const DsBadge.dot({
    this.size = DsBadgeSize.medium,
    this.tone = DsBadgeTone.brand,
    this.semanticLabel,
    super.key,
  }) : type = DsBadgeType.dot,
       count = 0;

  /// `Type=Count`.
  const DsBadge.count(
    this.count, {
    this.size = DsBadgeSize.small,
    this.tone = DsBadgeTone.error,
    this.semanticLabel,
    super.key,
  }) : type = DsBadgeType.count;

  /// Highest count shown as a number; larger counts show "99+".
  static const int maxCount = 99;

  final DsBadgeType type;

  /// Figma `Count`; only for [DsBadgeType.count].
  final int count;

  final DsBadgeSize size;
  final DsBadgeTone tone;

  /// What the badge adds to its parent's accessible label.
  final String? semanticLabel;

  /// Whether the badge draws anything: a dot always, a count above 0.
  /// Parents skip the badge and its gap otherwise.
  bool get isVisible => type == DsBadgeType.dot || count > 0;

  /// The text a count badge shows: the count, or "99+" above [maxCount].
  static String countText(int count) =>
      count > maxCount ? '$maxCount+' : '$count';

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final text = context.dsText;
    final small = size == DsBadgeSize.small;
    final semanticLabel = this.semanticLabel;

    if (type == DsBadgeType.dot) {
      final dot = SizedBox.square(
        dimension: small ? DsSize.badgeDotSmall : DsSize.badgeDotMedium,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            shape: const CircleBorder(),
            color: switch (tone) {
              DsBadgeTone.neutral => scheme.onSurfaceVariant,
              DsBadgeTone.brand => scheme.primary,
              DsBadgeTone.error => scheme.error,
            },
          ),
        ),
      );
      return semanticLabel == null
          ? ExcludeSemantics(child: dot)
          : Semantics(label: semanticLabel, child: dot);
    }

    if (count <= 0) return const SizedBox.shrink();
    final (background, foreground) = switch (tone) {
      DsBadgeTone.neutral => (
        scheme.surfaceContainerHighest,
        scheme.onSurface,
      ),
      DsBadgeTone.brand => (
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
      ),
      DsBadgeTone.error => (scheme.error, scheme.onError),
    };
    final minSize = small ? DsSize.badgeCountSmall : DsSize.badgeCountMedium;
    final style = small ? text.labelSmall : text.labelMedium;

    return Semantics(
      label: semanticLabel ?? countText(count),
      child: ExcludeSemantics(
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: minSize, minHeight: minSize),
          child: DecoratedBox(
            decoration: ShapeDecoration(
              shape: DsShape.shapeFull,
              color: background,
            ),
            child: Padding(
              padding: small
                  ? const EdgeInsets.symmetric(
                      horizontal: DsSpacing.spacing4,
                    )
                  : const EdgeInsets.symmetric(
                      horizontal: DsSpacing.spacing8,
                      vertical: DsSpacing.spacing4,
                    ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Text(
                  countText(count),
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  style: style?.copyWith(color: foreground),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
