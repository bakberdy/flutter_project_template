import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:design_system_widgetbook/src/product/common/product_filters_pickers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_mobile.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Product / Mobile / Events`: `Product/Mobile/QRScanner` of page
/// `06 — Product · Mobile`, one use case per scanner state. Sample texts are
/// catalogue content in the Figma copy, not app text.
abstract final class MobileEventsFolder {
  static const String name = 'Events';

  /// Families in catalogue order.
  static const List<String> families = [
    'QRScanner',
  ];

  static const double scannerHeight = 640;

  static const String scanHint = 'Наведите камеру на QR-код автора встречи';

  static const String checkHint = 'Отмечаем участие…';

  static double _width(BuildContext context, List<double> widths) =>
      context.knobs.object.segmented(
        // Widgetbook knob name. hardcoded-ui-text: allow
        label: 'Container width',
        options: widths,
        initialOption: widths.first,
        labelBuilder: (value) => value.toStringAsFixed(0),
      );

  static String _variant(Enum value) =>
      value.name[0].toUpperCase() + value.name.substring(1);

  static List<WidgetbookComponent> components() => [
    _qrScanner(),
  ];

  static WidgetbookFolder folder() =>
      WidgetbookFolder(name: name, children: components());

  static WidgetbookComponent _qrScanner() => WidgetbookComponent(
    name: 'QRScanner',
    useCases: [
      for (final state in QrScannerState.values)
        WidgetbookUseCase(
          name: _variant(state),
          builder: (context) => ActionStage(
            width: _width(context, ProductFiltersPickers.mobileWidths),
            child: SizedBox(
              height: scannerHeight,
              child: QrScannerFrame(
                state: state,
                hint: state == QrScannerState.scanning ? scanHint : checkHint,
              ),
            ),
          ),
        ),
    ],
  );
}
