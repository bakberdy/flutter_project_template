import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Product / Desktop / Attendance`: the Attendance tab of an event in the
/// Web Admin (BRQ-13 S7, A20, A22, R13): `AttendanceTable` with the
/// Organizer's locked automatic record, participants with and without a
/// record, earlier corrections and the read-only tab. It is composed from
/// design-system components and is still to be drawn in Figma (deferred-work
/// entry of story 204.2). Sample texts are catalogue content, not app text.
abstract final class DesktopAttendanceFolder {
  static const String name = 'Attendance';

  /// Families in catalogue order.
  static const List<String> families = ['AttendanceTable'];

  /// Figma `State` of `Product/Desktop/Attendance/AttendanceTable`.
  static const List<String> tableStates = [
    'Editable',
    'ReadOnly',
    'Loading',
    'Empty',
    'Error',
  ];

  static const List<double> tableWidths = [1400, 1112];

  static const double tableHeight = 520;

  static const AttendanceTableLabels readOnlyLabels = AttendanceTableLabels(
    tableLabel: 'Посещаемость встречи',
    personColumn: 'Участник',
    recordColumn: 'Отметка',
    methodsColumn: 'Способы',
    createdByColumn: 'Кто отметил',
    correctionsColumn: 'Исправления',
    emptyValue: '—',
    noCorrections: 'Исправлений нет',
  );

  static const AttendanceTableLabels editableLabels = AttendanceTableLabels(
    tableLabel: 'Посещаемость встречи',
    personColumn: 'Участник',
    recordColumn: 'Отметка',
    methodsColumn: 'Способы',
    createdByColumn: 'Кто отметил',
    correctionsColumn: 'Исправления',
    emptyValue: '—',
    noCorrections: 'Исправлений нет',
    actionsColumn: 'Действия',
  );

  static List<AttendanceRow> sampleRows({required bool editable}) => [
    const AttendanceRow(
      id: 'author',
      personLabel: 'Айгерим',
      recordLabel: 'Отмечено',
      hasRecord: true,
      methodsLabel: 'Автор',
      createdByLabel: 'Автоматически',
      createdAtLabel: '1 дек., 12:00',
      lockedLabel: 'Автоматическая отметка, только чтение',
    ),
    const AttendanceRow(
      id: 'dana',
      personLabel: 'Дана',
      recordLabel: 'Отмечено',
      hasRecord: true,
      methodsLabel: 'QR-код, Отметка организатора',
      createdByLabel: 'Организатор Айгерим',
      createdAtLabel: '1 дек., 13:10',
    ),
    AttendanceRow(
      id: 'marat',
      personLabel: 'Марат',
      recordLabel: 'Нет отметки',
      corrections: const [
        AttendanceCorrectionLine(
          actionLabel: 'Удалена',
          actorLabel: 'Модератор Дамир',
          timeLabel: '3 дек., 10:00',
          reasonLabel: 'Участник не пришёл, подтвердил организатор.',
          caseLabel: 'Обращение C-2026-0100',
        ),
      ],
      actions: editable
          ? [
              DsButton(
                label: 'Добавить отметку',
                size: DsButtonSize.small,
                expand: false,
                onPressed: () {},
              ),
            ]
          : const [],
    ),
  ];

  static double _width(BuildContext context, List<double> widths) =>
      context.knobs.object.segmented(
        // Widgetbook knob name. hardcoded-ui-text: allow
        label: 'Container width',
        options: widths,
        initialOption: widths.first,
        labelBuilder: (value) => value.toStringAsFixed(0),
      );

  static List<WidgetbookComponent> components() => [_attendanceTable()];

  static WidgetbookFolder folder() =>
      WidgetbookFolder(name: name, children: components());

  static WidgetbookComponent _attendanceTable() => WidgetbookComponent(
    name: 'AttendanceTable',
    useCases: [
      for (final state in tableStates)
        WidgetbookUseCase(
          name: state,
          builder: (context) => ActionStage(
            width: _width(context, tableWidths),
            child: SizedBox(
              height: tableHeight,
              child: AttendanceTable(
                rows: switch (state) {
                  'Editable' => sampleRows(editable: true),
                  'ReadOnly' => sampleRows(editable: false),
                  _ => const [],
                },
                labels: state == 'Editable' ? editableLabels : readOnlyLabels,
                empty: const DsTableMessage(
                  title: 'Участников нет',
                  description: 'На встречу никто не записался.',
                ),
                loading: state == 'Loading',
                error: state == 'Error'
                    ? DsTableMessage(
                        title: 'Не удалось загрузить посещаемость',
                        description: 'Проверьте соединение и повторите.',
                        actionLabel: 'Повторить',
                        onAction: () {},
                      )
                    : null,
              ),
            ),
          ),
        ),
    ],
  );
}
