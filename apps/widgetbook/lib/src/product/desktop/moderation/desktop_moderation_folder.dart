import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Product / Desktop / Moderation`: the moderation queue components of the
/// Web Admin (BRQ-13 S1, A2, A3): `DeadlineBadge`, `QueueTable`,
/// `QueueFilterContent` and the case view parts `CaseSection`, `CaseFacts`,
/// `CaseTimeline`, `CaseListTable` and the `ActionForm` of the action dialog
/// (story 202.4), one use case per deadline state and
/// per table state. They are composed from design-system components and are
/// still to be drawn in Figma (deferred-work entries of stories 202.1 and
/// 202.2). Sample texts are catalogue content, not app text.
abstract final class DesktopModerationFolder {
  static const String name = 'Moderation';

  /// Families in catalogue order.
  static const List<String> families = [
    'DeadlineBadge',
    'QueueTable',
    'QueueFilterContent',
    'CaseSection',
    'CaseFacts',
    'CaseTimeline',
    'CaseListTable',
    'ActionForm',
  ];

  static const List<double> badgeWidths = [240, 160];

  static const List<double> tableWidths = [1400, 1152];

  static const List<double> filterWidths = [400, 520];

  static const double tableHeight = 560;

  static const List<double> caseWidths = [720, 480];

  static const List<String> actionFormStates = [
    'Warn',
    'Suspend',
    'Restore',
    'Error',
  ];

  static const CaseListTableLabels caseListLabels = CaseListTableLabels(
    tableLabel: 'Обращения группы',
    caseColumn: 'Обращение',
    targetColumn: 'Объект',
    reporterColumn: 'Автор жалобы',
    statusColumn: 'Статус',
    severityColumn: 'Серьёзность',
    deadlineColumn: 'Юридический срок',
  );

  static const List<CaseFact> sampleFacts = [
    CaseFact(label: 'Категория', value: 'Спам'),
    CaseFact(label: 'Серьёзность', value: 'S2'),
    CaseFact(label: 'Исполнитель', value: 'Не назначено'),
    CaseFact(
      label: 'Юридический срок',
      value: 'Просрочено на 2 дня',
      isAlert: true,
    ),
  ];

  static const List<CaseTimelineEntry> sampleTimeline = [
    CaseTimelineEntry(
      statusLabel: 'Получено',
      timeLabel: '1 нояб., 10:00',
    ),
    CaseTimelineEntry(
      statusLabel: 'Рассмотрено',
      timeLabel: '2 нояб., 12:30',
      actorLabel: 'Модератор',
    ),
  ];

  static const List<String> listStates = ['Default', 'Loading', 'Empty'];

  static List<CaseListRow> sampleCases() => [
    for (final (index, name) in ['Айгерим', 'Дамир', 'Марат'].indexed)
      CaseListRow(
        id: 'case-$index',
        caseNumberLabel: 'C-2026-04${index + 10}',
        caseKindLabel: 'Жалоба',
        statusLabel: 'Получено',
        severityLabel: 'S2',
        targetLabel: 'Пикник на крыше',
        reporterLabel: name,
        deadline: QueueDeadline(
          relativeLabel: 'через ${index + 2} дня',
          absoluteLabel: '${index + 5} дек., 10:00',
        ),
      ),
  ];

  static const String legalDeadline = 'Юридический срок';

  static const String overdueMarker = 'Просрочено';

  static const String alertedMarker = 'Использовано 80 % времени';

  /// Figma `State` of `Product/Desktop/Moderation/DeadlineBadge`.
  static const Map<String, DeadlineTone> badgeStates = {
    // hardcoded-ui-text: allow
    'Normal': DeadlineTone.normal,
    // hardcoded-ui-text: allow
    'Alerted': DeadlineTone.alerted,
    // hardcoded-ui-text: allow
    'Overdue': DeadlineTone.overdue,
  };

  static const QueueTableLabels tableLabels = QueueTableLabels(
    tableLabel: 'Очередь модерации',
    caseColumn: 'Обращение',
    kindColumn: 'Тип и категория',
    targetColumn: 'Объект',
    severityColumn: 'Серьёзность',
    statusColumn: 'Статус и исполнитель',
    legalDeadlineColumn: legalDeadline,
    targetDeadlineColumn: 'Целевой срок',
    emptyValue: '—',
  );

  static const DsTableMessage emptyMessage = DsTableMessage(
    title: 'Очередь пуста',
    description: 'Открытых обращений нет.',
  );

  static QueueRow _row(
    String id, {
    required String number,
    required String title,
    required DeadlineTone tone,
    String itemKind = 'Обращение',
    String caseKind = 'Жалоба',
    String? reports,
  }) => QueueRow(
    id: id,
    itemKindLabel: itemKind,
    caseNumberLabel: number,
    caseKindLabel: caseKind,
    targetTypeLabel: 'Встреча',
    title: title,
    categoryLabel: 'Спам',
    severityLabel: 'S2',
    statusLabel: 'Получено',
    reportsLabel: reports,
    assigneeLabel: 'Не назначено',
    isOverdue: tone == DeadlineTone.overdue,
    legalDeadline: QueueDeadline(
      relativeLabel: tone == DeadlineTone.overdue
          ? 'просрочено на 2 дня'
          : 'через 4 дня',
      absoluteLabel: '1 дек., 10:00',
      tone: tone,
      markerLabel: switch (tone) {
        DeadlineTone.overdue => overdueMarker,
        DeadlineTone.alerted => alertedMarker,
        DeadlineTone.normal => null,
      },
    ),
    targetDeadline: const QueueDeadline(
      relativeLabel: 'через 1 день',
      absoluteLabel: '28 нояб., 18:00',
    ),
  );

  /// Overdue first, as the server sorts by the legal deadline.
  static final List<QueueRow> sampleRows = [
    _row(
      '1',
      number: 'C-2026-0412',
      title: 'Йога на закате',
      tone: DeadlineTone.overdue,
    ),
    _row(
      '2',
      number: 'C-2026-0418',
      title: 'Настольные игры',
      tone: DeadlineTone.alerted,
      caseKind: 'Апелляция',
    ),
    _row(
      '3',
      number: '—',
      title: 'Дубли жалоб на встречу',
      tone: DeadlineTone.normal,
      itemKind: 'Группа обращений',
      reports: '4 жалобы',
    ),
  ];

  /// Figma `State` of `Product/Desktop/Moderation/QueueTable`.
  static const List<String> tableStates = [
    'Default',
    'Loading',
    'Empty',
    'Error',
  ];

  static const List<FilterOption> severityOptions = [
    FilterOption(id: 'all', label: 'Все'),
    FilterOption(id: 's1', label: 'S1'),
    FilterOption(id: 's2', label: 'S2'),
  ];

  static const List<FilterOption> statusOptions = [
    FilterOption(id: 'all', label: 'Все'),
    FilterOption(id: 'received', label: 'Получено'),
    FilterOption(id: 'triaged', label: 'Рассмотрено'),
  ];

  static double _width(BuildContext context, List<double> widths) =>
      context.knobs.object.segmented(
        // Widgetbook knob name. hardcoded-ui-text: allow
        label: 'Container width',
        options: widths,
        initialOption: widths.first,
        labelBuilder: (value) => value.toStringAsFixed(0),
      );

  static List<WidgetbookComponent> components() => [
    _deadlineBadge(),
    _queueTable(),
    _queueFilterContent(),
    _caseSection(),
    _caseFacts(),
    _caseTimeline(),
    _caseListTable(),
    _actionForm(),
  ];

  static WidgetbookFolder folder() =>
      WidgetbookFolder(name: name, children: components());

  static WidgetbookComponent _deadlineBadge() => WidgetbookComponent(
    name: 'DeadlineBadge',
    useCases: [
      for (final MapEntry(key: name, value: tone) in badgeStates.entries)
        WidgetbookUseCase(
          name: name,
          builder: (context) => ActionStage(
            width: _width(context, badgeWidths),
            child: Padding(
              padding: const EdgeInsets.all(DsSpacing.spacing16),
              child: DeadlineBadge(
                deadlineLabel: legalDeadline,
                relativeLabel: tone == DeadlineTone.overdue
                    ? 'просрочено на 2 дня'
                    : 'через 4 дня',
                absoluteLabel: '1 дек., 10:00',
                tone: tone,
                markerLabel: switch (tone) {
                  DeadlineTone.overdue => overdueMarker,
                  DeadlineTone.alerted => alertedMarker,
                  DeadlineTone.normal => null,
                },
              ),
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _queueTable() => WidgetbookComponent(
    name: 'QueueTable',
    useCases: [
      for (final state in tableStates)
        WidgetbookUseCase(
          name: state,
          builder: (context) => ActionStage(
            width: _width(context, tableWidths),
            child: SizedBox(
              height: tableHeight,
              child: QueueTable(
                rows: state == 'Default' ? sampleRows : const [],
                labels: tableLabels,
                empty: emptyMessage,
                loading: state == 'Loading',
                error: state == 'Error'
                    ? DsTableMessage(
                        title: 'Не удалось загрузить очередь',
                        description: 'Проверьте соединение и повторите.',
                        actionLabel: 'Повторить',
                        onAction: () {},
                      )
                    : null,
                onRowTap: (_) {},
              ),
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _queueFilterContent() => WidgetbookComponent(
    name: 'QueueFilterContent',
    useCases: [
      WidgetbookUseCase(
        name: 'Default',
        builder: (context) => ActionStage(
          width: _width(context, filterWidths),
          child: const _QueueFilterHost(),
        ),
      ),
    ],
  );

  static WidgetbookComponent _caseSection() => WidgetbookComponent(
    name: 'CaseSection',
    useCases: [
      WidgetbookUseCase(
        name: 'Default',
        builder: (context) => ActionStage(
          width: _width(context, caseWidths),
          child: const Padding(
            padding: EdgeInsets.all(DsSpacing.spacing16),
            child: CaseSection(
              title: 'Автор жалобы',
              child: Text('Айгерим, 3 жалобы за последний год.'),
            ),
          ),
        ),
      ),
    ],
  );

  static WidgetbookComponent _caseFacts() => WidgetbookComponent(
    name: 'CaseFacts',
    useCases: [
      WidgetbookUseCase(
        name: 'Default',
        builder: (context) => ActionStage(
          width: _width(context, caseWidths),
          child: const Padding(
            padding: EdgeInsets.all(DsSpacing.spacing16),
            child: CaseFacts(facts: sampleFacts),
          ),
        ),
      ),
    ],
  );

  static WidgetbookComponent _caseTimeline() => WidgetbookComponent(
    name: 'CaseTimeline',
    useCases: [
      WidgetbookUseCase(
        name: 'Default',
        builder: (context) => ActionStage(
          width: _width(context, caseWidths),
          child: const Padding(
            padding: EdgeInsets.all(DsSpacing.spacing16),
            child: CaseTimeline(
              label: 'История обращения',
              entries: sampleTimeline,
            ),
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Empty',
        builder: (context) => ActionStage(
          width: _width(context, caseWidths),
          child: const Padding(
            padding: EdgeInsets.all(DsSpacing.spacing16),
            child: CaseTimeline(
              label: 'История обращения',
              entries: [],
              emptyLabel: 'Шагов пока нет.',
            ),
          ),
        ),
      ),
    ],
  );

  static WidgetbookComponent _caseListTable() => WidgetbookComponent(
    name: 'CaseListTable',
    useCases: [
      for (final state in listStates)
        WidgetbookUseCase(
          name: state,
          builder: (context) => ActionStage(
            width: _width(context, tableWidths),
            child: SizedBox(
              height: tableHeight,
              child: CaseListTable(
                rows: state == 'Default' ? sampleCases() : const [],
                labels: caseListLabels,
                empty: const DsTableMessage(
                  title: 'Обращений нет',
                  description: 'В этой группе пока нет обращений.',
                ),
                loading: state == 'Loading',
                onRowTap: (_) {},
              ),
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _actionForm() => WidgetbookComponent(
    name: 'ActionForm',
    useCases: [
      for (final state in actionFormStates)
        WidgetbookUseCase(
          name: state,
          builder: (context) => ActionStage(
            width: _width(context, caseWidths),
            child: Padding(
              padding: const EdgeInsets.all(DsSpacing.spacing16),
              child: _ActionFormHost(state: state),
            ),
          ),
        ),
    ],
  );
}

/// Holds the controllers so the fields can be typed in.
class _ActionFormHost extends StatefulWidget {
  const _ActionFormHost({required this.state});

  final String state;

  @override
  State<_ActionFormHost> createState() => _ActionFormHostState();
}

class _ActionFormHostState extends State<_ActionFormHost> {
  final _reason = TextEditingController();
  final _days = TextEditingController(text: '14');
  Object? _type;
  String? _rule;
  bool _minor = false;

  @override
  void initState() {
    super.initState();
    _type = switch (widget.state) {
      'Suspend' => 'suspend',
      'Restore' => 'restore',
      _ => 'warn',
    };
    _rule = widget.state == 'Restore' ? null : 'P6';
  }

  @override
  void dispose() {
    _reason.dispose();
    _days.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final suspend = widget.state == 'Suspend';
    final restore = widget.state == 'Restore';
    final failed = widget.state == 'Error';
    return ModerationActionForm<Object>(
      typeLabel: 'Действие',
      typeOptions: const [
        DsSelectOption(value: 'warn', label: 'Предупредить'),
        DsSelectOption(value: 'suspend', label: 'Приостановить аккаунт'),
        DsSelectOption(value: 'restore', label: 'Восстановить'),
      ],
      type: _type,
      onTypeChanged: restore ? null : (value) => setState(() => _type = value),
      ruleLabel: 'Правило',
      ruleOptions: const [
        DsSelectOption(value: 'P6', label: 'P6 · Мошенничество и обман'),
        DsSelectOption(value: 'P12', label: 'P12 · Травля и угрозы'),
      ],
      rule: _rule,
      onRuleChanged: (value) => setState(() => _rule = value),
      ruleRequired: !restore,
      ruleError: failed ? 'Выберите правило' : null,
      reasonLabel: 'Основание',
      reasonController: _reason,
      reasonRequired: !restore,
      reasonError: failed ? 'Опишите основание' : null,
      reasonMaxLength: 1000,
      duration: suspend
          ? ActionTextInput(
              label: 'Срок, дней',
              controller: _days,
              helperText: 'От 7 до 90 дней.',
              digitsOnly: true,
            )
          : null,
      flag: suspend
          ? ActionFlag(
              label: 'Подозрение на несовершеннолетнего',
              helperText: 'Запускает проверку возраста на 7 дней.',
              value: _minor,
              onChanged: (value) => setState(() => _minor = value),
            )
          : null,
      noticeTitle: suspend ? 'Что произойдёт' : null,
      notice: suspend
          ? 'Будущие опубликованные встречи снимутся с публикации, '
                'участники получат уведомление, чаты будут заморожены.'
          : null,
      errorTitle: failed ? 'Действие не применено' : null,
      errorMessage: failed ? 'Повторите попытку.' : null,
    );
  }
}

/// Holds the selections so taps change them.
class _QueueFilterHost extends StatefulWidget {
  const _QueueFilterHost();

  @override
  State<_QueueFilterHost> createState() => _QueueFilterHostState();
}

class _QueueFilterHostState extends State<_QueueFilterHost> {
  String _severity = 'all';
  String _status = 'all';
  bool _overdueOnly = false;

  @override
  Widget build(BuildContext context) => QueueFilterContent(
    groups: [
      QueueFilterGroup(
        title: 'Серьёзность',
        options: DesktopModerationFolder.severityOptions,
        selectedId: _severity,
        onSelected: (id) => setState(() => _severity = id),
      ),
      QueueFilterGroup(
        title: 'Статус',
        options: DesktopModerationFolder.statusOptions,
        selectedId: _status,
        onSelected: (id) => setState(() => _status = id),
      ),
    ],
    overdueOnlyLabel: 'Только просроченные',
    overdueOnly: _overdueOnly,
    onOverdueOnlyChanged: (value) => setState(() => _overdueOnly = value),
  );
}
