import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:material_ui/material_ui.dart';

/// `Status=Loading` of `Shared/Gallery`: an empty photo box on `Surface
/// Container High` with Corner/Large, at [height].
class DsGalleryPlaceholder extends StatelessWidget {
  const DsGalleryPlaceholder({required this.height, super.key});

  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: DecoratedBox(
      decoration: ShapeDecoration(
        shape: DsShape.shapeLarge,
        color: context.dsColors.surfaceContainerHigh,
      ),
    ),
  );
}
