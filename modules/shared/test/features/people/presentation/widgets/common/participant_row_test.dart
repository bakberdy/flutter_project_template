import 'package:design_system/design_system.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/product_harness.dart';

const _name = 'Айдана К.';

/// Gender-neutral captions without city or join time (BRQ-05 R11,
/// BRQ-02 R3).
const _captions = {
  ParticipantRole.organizer: 'Организатор встречи',
  ParticipantRole.joined: 'В списке участников',
  ParticipantRole.confirmed: 'Участие подтверждено',
  ParticipantRole.waitlisted: 'Лист ожидания',
  ParticipantRole.cancelled: 'Участие отменено',
  ParticipantRole.request: 'Заявка на участие',
  ParticipantRole.attendance: 'Отмечено по QR-коду',
};

ParticipantRow _row(
  ParticipantRole role, {
  VoidCallback? onTap,
  VoidCallback? onMore,
  VoidCallback? onApprove,
  VoidCallback? onDecline,
  bool attended = false,
  bool locked = false,
  ValueChanged<bool>? onAttendedChanged,
  String name = _name,
  String decline = 'Отклонить',
  String approve = 'Одобрить',
}) => ParticipantRow(
  role: role,
  name: name,
  caption: _captions[role],
  position: 2,
  onTap: onTap,
  onMore: onMore,
  declineLabel: decline,
  onDecline: onDecline,
  approveLabel: approve,
  onApprove: onApprove,
  attended: attended,
  attendanceLocked: locked,
  onAttendedChanged: onAttendedChanged,
);

void main() {
  usePackageAssets();
  final theme = DsTheme.light();
  final row = find.byType(ParticipantRow);

  testWidgets('anatomy: avatar 40, name and caption one line, 56 high', (
    tester,
  ) async {
    await pumpProduct(tester, _row(ParticipantRole.joined, onMore: () {}));
    expect(tester.getSize(row), const Size(408, 56));
    final avatar = tester.widget<DsAvatar>(find.byType(DsAvatar));
    expect(avatar.size, DsAvatarSize.medium);
    expect(avatar.name, _name);
    final name = tester.widget<Text>(find.text(_name));
    expect(name.maxLines, 1);
    expect(name.overflow, TextOverflow.ellipsis);
    expect(name.style?.fontSize, theme.textTheme.titleMedium?.fontSize);
    expect(name.style?.color, theme.colorScheme.onSurface);
    final caption = tester.widget<Text>(find.text('В списке участников'));
    expect(caption.maxLines, 1);
    expect(caption.style?.fontSize, theme.textTheme.bodySmall?.fontSize);
    expect(caption.style?.color, theme.colorScheme.onSurfaceVariant);
    expect(
      tester.getTopLeft(find.text(_name)).dx -
          tester.getTopRight(find.byType(DsAvatar)).dx,
      12,
    );
    // Position only for the waitlist.
    expect(find.text('2'), findsNothing);
  });

  testWidgets('trailing control per role', (tester) async {
    for (final role in ParticipantRole.values) {
      await pumpProduct(tester, _row(role, onMore: () {}));
      final more = find.byType(DsIconButton);
      final buttons = find.byType(DsButton);
      final checkbox = find.byType(DsCheckbox);
      switch (role) {
        case ParticipantRole.request:
          expect(more, findsNothing, reason: '$role');
          expect(buttons, findsNWidgets(2), reason: '$role');
          expect(checkbox, findsNothing, reason: '$role');
        case ParticipantRole.attendance:
          expect(more, findsNothing, reason: '$role');
          expect(buttons, findsNothing, reason: '$role');
          expect(checkbox, findsOneWidget, reason: '$role');
          expect(tester.getSize(row).height, 56, reason: '$role');
        case _:
          expect(more, findsOneWidget, reason: '$role');
          expect(buttons, findsNothing, reason: '$role');
          expect(checkbox, findsNothing, reason: '$role');
      }
      expect(
        find.text('2'),
        role == ParticipantRole.waitlisted ? findsOneWidget : findsNothing,
        reason: '$role',
      );
    }
  });

  testWidgets('More is hidden without onMore and named after the person', (
    tester,
  ) async {
    await pumpProduct(tester, _row(ParticipantRole.organizer));
    expect(find.byType(DsIconButton), findsNothing);
    var more = 0;
    await pumpProduct(
      tester,
      _row(ParticipantRole.organizer, onMore: () => more++),
    );
    expect(
      tester.widget<DsIconButton>(find.byType(DsIconButton)).semanticLabel,
      'Действия: $_name',
    );
    await tester.tap(find.byType(DsIconButton));
    expect(more, 1);
  });

  testWidgets('request: Decline and Approve do not tap the row', (
    tester,
  ) async {
    var taps = 0;
    var approved = 0;
    var declined = 0;
    await pumpProduct(
      tester,
      _row(
        ParticipantRole.request,
        onTap: () => taps++,
        onApprove: () => approved++,
        onDecline: () => declined++,
      ),
    );
    final decline = tester.widget<DsButton>(find.byType(DsButton).first);
    expect(decline.type, DsButtonType.text);
    expect(decline.size, DsButtonSize.small);
    final approve = tester.widget<DsButton>(find.byType(DsButton).last);
    expect(approve.type, DsButtonType.primary);
    await tester.tap(find.text('Одобрить'));
    await tester.tap(find.text('Отклонить'));
    expect((approved, declined, taps), (1, 1, 0));
    await tester.tap(find.text(_name));
    expect(taps, 1);
  });

  testWidgets('request: a loading Approve ignores taps and keeps its size', (
    tester,
  ) async {
    var approved = 0;
    await pumpProduct(
      tester,
      _row(ParticipantRole.request, onApprove: () => approved++),
    );
    final before = tester.getSize(find.byType(DsButton).last);
    await pumpProduct(
      tester,
      ParticipantRow(
        role: ParticipantRole.request,
        name: _name,
        declineLabel: 'Отклонить',
        approveLabel: 'Одобрить',
        approveLoading: true,
        onApprove: () => approved++,
      ),
    );
    final buttons = tester.widgetList<DsButton>(find.byType(DsButton));
    expect(buttons.map((b) => b.loading), [false, true]);
    expect(tester.getSize(find.byType(DsButton).last), before);
    await tester.tap(find.byType(DsButton).last, warnIfMissed: false);
    expect(approved, 0);
  });

  testWidgets('request: a loading Decline shows only on Decline', (
    tester,
  ) async {
    await pumpProduct(
      tester,
      const ParticipantRow(
        role: ParticipantRole.request,
        name: _name,
        declineLabel: 'Отклонить',
        approveLabel: 'Одобрить',
        declineLoading: true,
      ),
    );
    final buttons = tester.widgetList<DsButton>(find.byType(DsButton));
    expect(buttons.map((b) => b.loading), [true, false]);
  });

  testWidgets('More shows the loading state and ignores taps', (tester) async {
    var more = 0;
    await pumpProduct(
      tester,
      ParticipantRow(
        role: ParticipantRole.waitlisted,
        name: _name,
        moreLoading: true,
        onMore: () => more++,
      ),
    );
    expect(
      tester.widget<DsIconButton>(find.byType(DsIconButton)).loading,
      isTrue,
    );
    await tester.tap(find.byType(DsIconButton), warnIfMissed: false);
    expect(more, 0);
  });

  testWidgets('attendance: checkbox reports, locked organizer row', (
    tester,
  ) async {
    final changes = <bool>[];
    await pumpProduct(
      tester,
      _row(ParticipantRole.attendance, onAttendedChanged: changes.add),
    );
    var box = tester.widget<DsCheckbox>(find.byType(DsCheckbox));
    expect(box.selection, DsCheckboxSelection.unchecked);
    expect(box.availability, DsFieldAvailability.enabled);
    expect(box.semanticLabel, 'Отметить присутствие: $_name');
    await tester.tap(find.byType(DsCheckbox));
    expect(changes, [true]);

    await pumpProduct(
      tester,
      _row(
        ParticipantRole.attendance,
        locked: true,
        onAttendedChanged: changes.add,
      ),
    );
    box = tester.widget<DsCheckbox>(find.byType(DsCheckbox));
    expect(box.selection, DsCheckboxSelection.checked);
    expect(box.availability, DsFieldAvailability.disabled);
    await tester.tap(find.byType(DsCheckbox), warnIfMissed: false);
    expect(changes, [true]);
  });

  testWidgets('row is one button; keyboard and focus order', (tester) async {
    var taps = 0;
    var more = 0;
    final handle = tester.ensureSemantics();
    await pumpProduct(
      tester,
      _row(
        ParticipantRole.waitlisted,
        onTap: () => taps++,
        onMore: () => more++,
      ),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel(RegExp(_name)).first),
      matchesSemantics(
        isButton: true,
        hasTapAction: true,
        hasFocusAction: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        label: 'Место в очереди: 2\n$_name\nЛист ожидания',
        children: [
          matchesSemantics(
            isButton: true,
            label: 'Действия: $_name',
            hasTapAction: true,
            hasFocusAction: true,
            hasEnabledState: true,
            isEnabled: true,
            isFocusable: true,
          ),
        ],
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect((taps, more), (1, 0));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect((taps, more), (1, 1));
    handle.dispose();
  });

  testWidgets('long names ellipsize; unbounded width is 408', (tester) async {
    await pumpProduct(
      tester,
      _row(
        ParticipantRole.request,
        name: 'Айдана Кенжебекқызы Нұрсұлтанова-Әбілқайырова',
      ),
      width: 320,
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
    await pumpProduct(tester, _row(ParticipantRole.joined), width: null);
    expect(tester.getSize(row).width, 408);
  });

  testWidgets("request semantics carry the person's name", (tester) async {
    final handle = tester.ensureSemantics();
    await pumpProduct(
      tester,
      _row(ParticipantRole.request, onApprove: () {}, onDecline: () {}),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Одобрить заявку: $_name')),
      matchesSemantics(
        isButton: true,
        label: 'Одобрить заявку: $_name',
        hasTapAction: true,
        hasFocusAction: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
      ),
    );
    expect(find.bySemanticsLabel('Отклонить заявку: $_name'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('408 × 1: short actions stay in the 56 high row', (tester) async {
    // The test font draws every glyph a full em wide, so the Figma labels
    // would not fit; short labels show the inline layout.
    await pumpProduct(
      tester,
      _row(ParticipantRole.request, decline: 'Нет', approve: 'Да'),
    );
    expect(tester.getSize(row), const Size(408, 56));
    final approve = tester.getRect(find.byType(DsButton).last);
    expect(approve.right, 408 + 16);
    expect(approve.center.dy, tester.getRect(row).center.dy);
    expect(
      tester.getRect(find.byType(DsButton).first).left,
      greaterThan(tester.getRect(find.text(_name)).left),
    );
  });

  testWidgets('320 × 2: actions under the name, name keeps its minimum', (
    tester,
  ) async {
    await pumpProduct(
      tester,
      _row(ParticipantRole.request),
      width: 320,
      textScale: 2,
    );
    final name = tester.getRect(find.text(_name));
    final approve = tester.getRect(find.byType(DsButton).last);
    expect(approve.top, greaterThanOrEqualTo(name.bottom));
    expect(approve.right, 320 + 16);
    final identity = tester.getRect(
      find.ancestor(of: find.text(_name), matching: find.byType(Column)).first,
    );
    expect(
      identity.width,
      greaterThanOrEqualTo(DsSize.participantNameMinWidth),
    );
  });

  testWidgets('empty action labels never leave an empty actions row', (
    tester,
  ) async {
    await pumpProduct(
      tester,
      _row(ParticipantRole.request, decline: '', approve: ''),
      width: 320,
      textScale: 2,
    );
    expect(find.byType(DsButton), findsNothing);
    expect(tester.getSize(row).height, lessThan(120));
  });

  testWidgets('request row lays out the same dry and in intrinsics', (
    tester,
  ) async {
    await pumpProduct(
      tester,
      IntrinsicHeight(child: _row(ParticipantRole.request)),
      width: 320,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('attendance: row tap opens the profile, checkbox toggles', (
    tester,
  ) async {
    var taps = 0;
    final changes = <bool>[];
    await pumpProduct(
      tester,
      _row(
        ParticipantRole.attendance,
        onTap: () => taps++,
        onAttendedChanged: changes.add,
      ),
    );
    await tester.tap(find.text(_name));
    expect(taps, 1);
    expect(changes, isEmpty);
    await tester.tap(find.byType(DsCheckbox));
    expect(taps, 1);
    expect(changes, [true]);
  });

  testWidgets('a waitlist position starts at 1', (tester) async {
    expect(
      () => ParticipantRow(
        role: ParticipantRole.waitlisted,
        name: _name,
        position: 0,
      ),
      throwsAssertionError,
    );
  });

  testWidgets('RTL: actions at the start edge', (tester) async {
    await pumpProduct(
      tester,
      _row(ParticipantRole.request, decline: 'Нет', approve: 'Да'),
      direction: TextDirection.rtl,
    );
    expect(
      tester.getRect(find.byType(DsButton).last).right,
      lessThan(tester.getRect(find.byType(DsAvatar)).left),
    );
  });

  productGoldens(
    'participant_row',
    () => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final role in ParticipantRole.values)
          _row(
            role,
            onTap: () {},
            onMore: () {},
            onApprove: () {},
            onDecline: () {},
            attended: true,
            locked: role == ParticipantRole.attendance,
            onAttendedChanged: (_) {},
          ),
        _row(
          ParticipantRole.attendance,
          onAttendedChanged: (_) {},
          name: 'Ерлан Б.',
        ),
      ],
    ),
  );
}
