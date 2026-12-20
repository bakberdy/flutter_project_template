import 'package:design_system/design_system.dart';
import 'package:design_system/src/common/pickers/internal/ds_calendar_day.dart';
import 'package:design_system/src/common/pickers/internal/native/messages.g.dart';
import 'package:design_system/src/common/pickers/internal/native/native_pickers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Today in every picker test: Friday, 30 October 2026 (Figma sample).
final DateTime pickerToday = DateTime(2026, 10, 30);
final DateTime pickerFirst = DateTime(2026);
final DateTime pickerLast = DateTime(2027, 12, 31);

/// A host with no system pickers, as on a platform without the plugin: every
/// call fails the way an unanswered channel does, so the design system falls
/// back to its Flutter pickers.
class NoSystemPickers extends NativePickersHostApi {
  static PlatformException get _error =>
      PlatformException(code: 'channel-error', message: 'no host');

  @override
  Future<NativeDay?> pickDate(
    NativePickerStyle style,
    NativeDay first,
    NativeDay last,
    NativeDay? initial,
  ) async => throw _error;

  @override
  Future<NativeTime?> pickTime(
    NativePickerStyle style,
    NativeTime initial,
    int minuteInterval,
    bool use24Hour,
  ) async => throw _error;
}

/// Pumps a themed app [width] × [height] in [locale] whose page shows
/// [child] at the top with the window's height as its limit, or (with
/// [open]) an `open` button that calls [open] with its context; the button
/// holds [openerFocus] so a test can check that focus returns to it.
Future<void> pumpPickerApp(
  WidgetTester tester, {
  Widget? child,
  void Function(BuildContext context)? open,
  double width = 440,
  double height = 900,
  Locale locale = const Locale('en'),
  double textScale = 1,
  bool reducedMotion = false,
  TextDirection? textDirection,
  FocusNode? openerFocus,
}) async {
  NativePickers.useHostApi(NoSystemPickers());
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      // `DsTheme.light()` is cached with the platform of its first call, so a
      // platform variant needs it passed again.
      theme: DsTheme.light().copyWith(platform: defaultTargetPlatform),
      localizationsDelegates: const [
        ...GlobalMaterialLocalizations.delegates,
        DesignSystemLocalizations.delegate,
      ],
      supportedLocales: DesignSystemLocalizations.supportedLocales,
      locale: locale,
      builder: (context, app) {
        final media = MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            disableAnimations: reducedMotion,
          ),
          child: app ?? const SizedBox.shrink(),
        );
        return textDirection == null
            ? media
            : Directionality(textDirection: textDirection, child: media);
      },
      home: Scaffold(
        body: open != null
            ? Center(
                child: Builder(
                  builder: (context) => Focus(
                    focusNode: openerFocus,
                    child: GestureDetector(
                      onTap: () => open(context),
                      child: const Padding(
                        padding: EdgeInsets.all(12),
                        child: Text('open'),
                      ),
                    ),
                  ),
                ),
              )
            : Align(alignment: Alignment.topCenter, child: child),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// The calendar day cell showing [day] (the first one when two months
/// show it).
Finder dayCell(int day) => find
    .ancestor(of: find.text('$day'), matching: find.byType(DsCalendarDay))
    .first;

DsCalendarDay dayWidget(WidgetTester tester, int day) =>
    tester.widget<DsCalendarDay>(dayCell(day));

/// The day carrying the keyboard focus ring, or null.
String? focusedDay(WidgetTester tester) {
  for (final day in tester.widgetList<DsCalendarDay>(
    find.byType(DsCalendarDay),
  )) {
    if (day.focused) return day.label;
  }
  return null;
}

DsButton buttonLabelled(WidgetTester tester, String label) =>
    tester.widget<DsButton>(find.widgetWithText(DsButton, label));

/// Focuses the opener, opens the overlay, closes it with Escape and checks
/// that focus is back on the opener.
Future<void> expectFocusReturns(
  WidgetTester tester,
  void Function(BuildContext context) open, {
  double width = 390,
}) async {
  final opener = FocusNode();
  addTearDown(opener.dispose);
  await pumpPickerApp(tester, width: width, open: open, openerFocus: opener);
  opener.requestFocus();
  await tester.pump();
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  expect(opener.hasPrimaryFocus, isFalse);
  await tester.sendKeyEvent(LogicalKeyboardKey.escape);
  await tester.pumpAndSettle();
  expect(opener.hasPrimaryFocus, isTrue);
}
