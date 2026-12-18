import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The `DsSnackbar` on screen (it shows through the messenger's
/// `SnackBar`); `DsSnackbarView` is internal to the design system.
Finder findSnackbar() => find.byType(SnackBar);

/// The text [message] inside the snackbar on screen.
Finder findSnackbarText(String message) =>
    find.descendant(of: findSnackbar(), matching: find.text(message));

/// The text of every `Text` of the tree.
Iterable<String> shownTexts(WidgetTester tester) => [
  for (final text in tester.widgetList<Text>(find.byType(Text)))
    text.data ?? text.textSpan?.toPlainText() ?? '',
];
