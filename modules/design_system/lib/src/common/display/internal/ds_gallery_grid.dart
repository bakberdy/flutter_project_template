import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// `Layout=Grid` of `Shared/Gallery`: [children] in rows of two with gap
/// 12 both ways; an odd last child keeps half the width.
class DsGalleryGrid extends StatelessWidget {
  const DsGalleryGrid({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: DsSpacing.spacing12,
    children: [
      for (var index = 0; index < children.length; index += 2)
        _GalleryRow(
          start: children[index],
          end: index + 1 < children.length ? children[index + 1] : null,
        ),
    ],
  );
}

/// `Photo row`: two equal columns, gap 12.
class _GalleryRow extends StatelessWidget {
  const _GalleryRow({required this.start, required this.end});

  final Widget start;
  final Widget? end;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: DsSpacing.spacing12,
    children: [
      Expanded(child: start),
      Expanded(child: end ?? const SizedBox.shrink()),
    ],
  );
}
