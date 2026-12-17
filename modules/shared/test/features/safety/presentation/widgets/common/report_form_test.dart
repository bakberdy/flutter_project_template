import 'package:brand/brand.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/product_harness.dart';

const _reasons = [
  ReportReason(id: 'R11', label: 'Спам или реклама'),
  ReportReason(id: 'R6', label: 'Оскорбления или преследование'),
  ReportReason(id: 'R1', label: 'Угроза или опасное поведение'),
  ReportReason(id: 'R16', label: 'Другая причина'),
];

/// Copy in the «вы» register (decision R1).
ReportForm _form({
  String? selected,
  String? reasonError,
  bool submitting = false,
  bool offline = false,
  bool block = false,
  bool showBlock = false,
  bool emergency = false,
  ValueChanged<String>? onReason,
  ValueChanged<bool>? onOffline,
  ValueChanged<bool>? onContact,
  ValueChanged<bool>? onBlock,
  VoidCallback? onSubmit,
  VoidCallback? onCancel,
  VoidCallback? onScreenshots,
  VoidCallback? onEmergency,
  bool emergencyCallback = true,
}) => ReportForm(
  title: 'Пожаловаться',
  subject: 'Встреча «На Көк-Жайлау вместе»',
  reasonsTitle: 'Что произошло?',
  reasons: _reasons,
  selectedReasonId: selected,
  onReasonChanged: onReason ?? (_) {},
  reasonError: reasonError,
  comment: DsTextArea(
    label: 'Комментарий',
    placeholder: 'Добавьте детали, которые помогут разобраться',
    helperText: 'От 20 до 1 000 символов',
    maxLength: 1000,
    availability: submitting
        ? DsFieldAvailability.disabled
        : DsFieldAvailability.enabled,
  ),
  screenshotsLabel: 'Добавить скриншоты · до 3',
  onAddScreenshots: onScreenshots ?? () {},
  offlineLabel: 'Это случилось на встрече офлайн',
  offlineDescription: 'Укажите дату — поле появится после отметки',
  offline: offline,
  onOfflineChanged: onOffline ?? (_) {},
  offlineDate: const Text('date field'),
  contactLabel: '${BrandConfig.appName} может связаться со мной',
  contactDescription: 'По номеру телефона из профиля',
  contact: false,
  onContactChanged: onContact ?? (_) {},
  blockLabel: showBlock ? 'Также заблокировать пользователя' : null,
  block: block,
  onBlockChanged: onBlock ?? (_) {},
  note:
      'Не добавляйте лишние персональные данные. При жалобе на встречу офлайн '
      'человек может догадаться, кто её отправил.',
  emergencyTitle: emergency
      ? 'Если вам угрожает опасность сейчас, звоните 112'
      : null,
  emergencyActionLabel: 'Позвонить 112',
  onEmergencyAction: emergencyCallback ? onEmergency ?? () {} : null,
  submitLabel: 'Отправить жалобу',
  onSubmit: onSubmit ?? () {},
  cancelLabel: 'Отмена',
  onCancel: onCancel ?? () {},
  submitting: submitting,
);

void main() {
  usePackageAssets();
  final theme = DsTheme.light();

  testWidgets('empty: header, radios, area, two checkboxes, two buttons', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    String? reason;
    final calls = <String>[];
    await pumpProduct(
      tester,
      _form(
        onReason: (id) => reason = id,
        onOffline: (value) => calls.add('offline $value'),
        onContact: (value) => calls.add('contact $value'),
        onScreenshots: () => calls.add('screenshots'),
        onSubmit: () => calls.add('submit'),
        onCancel: () => calls.add('cancel'),
      ),
      width: 560,
    );
    expect(
      tester.getSemantics(find.text('Пожаловаться')),
      isSemantics(isHeader: true),
    );
    expect(find.byType(DsRadio<String>), findsNWidgets(4));
    expect(find.byType(DsCheckbox), findsNWidgets(2));
    expect(find.text('date field'), findsNothing);
    expect(find.byType(DsBanner), findsNothing);
    final buttons = tester.widgetList<DsButton>(find.byType(DsButton)).toList();
    expect(buttons.map((button) => button.type), [
      DsButtonType.text,
      DsButtonType.primary,
      DsButtonType.outlined,
    ]);
    expect(tester.getSize(find.byType(DsButton).last).width, 560);
    await tester.tap(find.text('Угроза или опасное поведение'));
    expect(reason, 'R1');
    await tester.tap(find.text('Это случилось на встрече офлайн'));
    await tester.tap(
      find.text('${BrandConfig.appName} может связаться со мной'),
    );
    await tester.tap(find.text('Добавить скриншоты · до 3'));
    await tester.ensureVisible(find.text('Отправить жалобу'));
    await tester.tap(find.text('Отправить жалобу'));
    await tester.tap(find.text('Отмена'));
    expect(calls, [
      'offline true',
      'contact true',
      'screenshots',
      'submit',
      'cancel',
    ]);
    handle.dispose();
  });

  testWidgets('reason error in Error; offline date; block; 112 banner', (
    tester,
  ) async {
    bool? blocked;
    var called = 0;
    await pumpProduct(
      tester,
      _form(
        reasonError: 'Выберите причину обращения',
        offline: true,
        showBlock: true,
        onBlock: (value) => blocked = value,
        emergency: true,
        onEmergency: () => called++,
      ),
    );
    expect(
      tester.widget<Text>(find.text('Выберите причину обращения')).style?.color,
      theme.colorScheme.error,
    );
    expect(find.text('date field'), findsOneWidget);
    expect(find.byType(DsCheckbox), findsNWidgets(3));
    await tester.tap(find.text('Также заблокировать пользователя'));
    expect(blocked, isTrue);
    final banner = tester.widget<DsBanner>(find.byType(DsBanner));
    expect(banner.tone, DsBannerTone.warning);
    await tester.tap(find.text('Позвонить 112'));
    expect(called, 1);
  });

  testWidgets('submitting: loading submit, other controls disabled', (
    tester,
  ) async {
    await pumpProduct(
      tester,
      _form(selected: 'R1', submitting: true, emergency: true),
    );
    final buttons = tester.widgetList<DsButton>(find.byType(DsButton)).toList();
    // Screenshots, 112, submit, cancel.
    expect(buttons.map((button) => button.label), [
      'Добавить скриншоты · до 3',
      'Позвонить 112',
      'Отправить жалобу',
      'Отмена',
    ]);
    expect(buttons[0].onPressed, isNull);
    expect(buttons[1].onPressed, isNull);
    expect(buttons[2].loading, isTrue);
    expect(buttons[3].onPressed, isNull);
    expect(
      tester
          .widgetList<DsCheckbox>(find.byType(DsCheckbox))
          .map((checkbox) => checkbox.availability),
      everyElement(DsFieldAvailability.disabled),
    );
    expect(
      tester
          .widgetList<DsRadio<String>>(find.byType(DsRadio<String>))
          .map((radio) => radio.availability),
      everyElement(DsFieldAvailability.disabled),
    );
  });

  testWidgets('the 112 action hides without its callback', (tester) async {
    await pumpProduct(tester, _form(emergency: true, emergencyCallback: false));
    expect(find.byType(DsBanner), findsOneWidget);
    expect(find.text('Позвонить 112'), findsNothing);
  });

  testWidgets('reason ids are unique and the selection is one of them', (
    tester,
  ) async {
    await pumpProduct(tester, _form(selected: 'R99'));
    expect(tester.takeException(), isNotNull);
    await pumpProduct(
      tester,
      ReportForm(
        title: 'Пожаловаться',
        reasonsTitle: 'Что произошло?',
        reasons: const [
          ReportReason(id: 'R1', label: 'Угроза'),
          ReportReason(id: 'R1', label: 'Другое'),
        ],
        selectedReasonId: null,
        onReasonChanged: (_) {},
        comment: const SizedBox.shrink(),
        offlineLabel: 'Офлайн',
        offline: false,
        onOfflineChanged: (_) {},
        contactLabel: 'Связаться',
        contact: false,
        onContactChanged: (_) {},
        submitLabel: 'Отправить',
        onSubmit: () {},
        cancelLabel: 'Отмена',
        onCancel: () {},
      ),
    );
    expect(tester.takeException(), isNotNull);
  });

  testWidgets('unbounded 560; 320 × 2 Kazakh fits', (tester) async {
    await pumpProduct(tester, _form(), width: null);
    expect(
      tester.getSize(find.byType(ReportForm)).width,
      DsSize.productPanelWidth,
    );
    await pumpProduct(
      tester,
      _form(offline: true, showBlock: true, emergency: true),
      width: 320,
      textScale: 2,
      locale: const Locale('kk'),
    );
    expect(tester.takeException(), isNull);
  });

  productGoldens(
    'report_form',
    () => _form(
      selected: 'R1',
      reasonError: 'Выберите причину обращения',
      showBlock: true,
      emergency: true,
    ),
    width: 560,
  );
}
