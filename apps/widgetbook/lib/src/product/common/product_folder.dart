import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:design_system_widgetbook/src/base/common/data_display/data_display_knobs.dart';
import 'package:design_system_widgetbook/src/base/common/selection/selection_value_host.dart';
import 'package:design_system_widgetbook/src/product/common/product_events_places.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Product / Common / People`, `Profile` and `Events`: the people and
/// profile components and AttendanceSummary of page `04 — Product · Shared`
/// (package `shared`), one use case per Figma variant, each in a stage with
/// a container-width knob. Sample texts are catalogue content in the Figma
/// copy, not app text; captions are gender-neutral and carry no city or
/// join time (BRQ-05 R11).
abstract final class ProductFolder {
  static const List<String> families = [
    ...peopleFamilies,
    ...profileFamilies,
    ...eventsFamilies,
  ];

  /// `Product / Common / People`.
  static const List<String> peopleFamilies = ['ParticipantRow', 'RequestRow'];

  /// `Product / Common / Profile`.
  static const List<String> profileFamilies = [
    'ProfileHeader',
    'ProfileStats',
    'ReliabilityCard',
  ];

  /// `Product / Common / Events` (with [ProductEventsPlaces.eventsFamilies]).
  static const List<String> eventsFamilies = ['AttendanceSummary'];

  /// Stage widths: Figma 408 / 440, a common 360 and the narrowest 320.
  static const List<double> widths = [408, 360, 320];
  static const List<double> headerWidths = [440, 360, 320];

  /// ReliabilityCard: Figma 358 and the narrowest 320.
  static const List<double> cardWidths = [358, 320];

  static const String personName = 'Айдана К.';
  static const String decline = 'Отклонить';
  static const String approve = 'Одобрить';

  /// Figma `Role` → a gender-neutral caption.
  static const Map<ParticipantRole, String> participantCaptions = {
    ParticipantRole.organizer: 'Организатор встречи',
    ParticipantRole.joined: 'В списке участников',
    ParticipantRole.confirmed: 'Участие подтверждено',
    ParticipantRole.waitlisted: 'Лист ожидания',
    ParticipantRole.cancelled: 'Участие отменено',
    ParticipantRole.request: 'Заявка на участие',
    ParticipantRole.attendance: 'Отмечено по QR-коду',
  };

  static const String requestType = 'Апелляция · KZ-2026-000123';
  static const String requestSubject = 'Ограничение «только с одобрением»';
  static const String requestMeta = 'Подана 9 нояб. · ответ до 12 нояб.';

  /// Figma `Status` → status label text.
  static String requestLabel(RequestStatus status) => switch (status) {
    RequestStatus.underReview => 'На рассмотрении',
    RequestStatus.approved => 'Одобрена',
    RequestStatus.rejected => 'Отклонена',
    RequestStatus.cancelled => 'Отозвана',
    RequestStatus.done => 'Завершена',
  };

  static const String reliabilityTitle = 'Ваша надёжность';
  static const String reliabilityDescription =
      'Видна только вам. Вы пришли на 9 из 10 подтверждённых встреч.';

  /// Figma `State` → the action label.
  static const Map<ReliabilityState, String> reliabilityActions = {
    ReliabilityState.normal: 'Как считается',
    ReliabilityState.restricted: 'Подробнее и обжаловать',
  };

  static const String statsCreated = '24';
  static const String statsCreatedLabel = 'встреч создано';
  static const String statsAttended = '31';
  static const String statsAttendedLabel = 'встреч посещено';
  static const String statsRate = '80 %';
  static const int statsRateMeter = 8;
  static const String statsRateLabel = 'явка на встречах человека';
  static const String statsCancellations = '1';
  static const String statsCancellationsLabel = 'отмена за 90 дней';
  static const String statsCancellationsNote = '+1 форс-мажор';
  static const String statsHow = 'Как считаем — только встречи с отметкой явки';
  static const String statsPendingNote =
      'покажем после 3 встреч с отметкой явки';

  static const String headerMeta =
      'Алматы · в Example 1 год 2 месяца · Русский, Қазақша';
  static const String commercial = 'Коммерческий';
  static const String addCover = 'Добавить обложку';
  static const String changeCover = 'Изменить обложку';
  static const String edit = 'Редактировать';
  static const String coverAlt = 'Горы над Алматы';

  static const String summaryTitle = 'Отмечено 4 из 10';
  static const String summaryHint =
      'Покажите QR-код участникам или отметьте их вручную до пн, 16 ноября, '
      '00:00';

  static List<WidgetbookComponent> components() => [
    _participantRow(),
    _requestRow(),
    _profileHeader(),
    _profileStats(),
    _reliabilityCard(),
    _attendanceSummary(),
  ];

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

  static WidgetbookComponent _participantRow() => WidgetbookComponent(
    name: 'ParticipantRow',
    useCases: [
      for (final role in ParticipantRole.values)
        WidgetbookUseCase(
          name: _variant(role),
          builder: (context) {
            final person = context.knobs.string(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Name',
              initialValue: personName,
            );
            final caption = context.knobs.string(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Caption',
              initialValue: participantCaptions[role] ?? '',
            );
            final photo = context.knobs.boolean(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Photo',
            );
            final locked = context.knobs.boolean(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Locked (organizer)',
            );
            final loading = context.knobs.boolean(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Loading (Approve, Decline, More)',
            );
            return ActionStage(
              width: _width(context, widths),
              child: SelectionValueHost<bool>(
                key: ValueKey(role),
                initialValue: false,
                builder: (context, attended, onAttended) => ParticipantRow(
                  role: role,
                  name: person,
                  caption: caption.isEmpty ? null : caption,
                  avatar: photo ? DataDisplayKnobs.photo : null,
                  position: 2,
                  onTap: () {},
                  onMore: () {},
                  moreLoading: loading,
                  declineLabel: decline,
                  onDecline: () {},
                  declineLoading: loading,
                  approveLabel: approve,
                  onApprove: () {},
                  approveLoading: loading,
                  attended: attended,
                  attendanceLocked: locked,
                  onAttendedChanged: onAttended,
                ),
              ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent _requestRow() => WidgetbookComponent(
    name: 'RequestRow',
    useCases: [
      for (final status in RequestStatus.values)
        WidgetbookUseCase(
          name: _variant(status),
          builder: (context) => ActionStage(
            width: _width(context, widths),
            child: RequestRow(
              type: context.knobs.string(
                // Widgetbook knob name. hardcoded-ui-text: allow
                label: 'Type',
                initialValue: requestType,
              ),
              subject: context.knobs.string(
                // Widgetbook knob name. hardcoded-ui-text: allow
                label: 'Subject',
                initialValue: requestSubject,
              ),
              meta: context.knobs.string(
                // Widgetbook knob name. hardcoded-ui-text: allow
                label: 'Meta',
                initialValue: requestMeta,
              ),
              status: status,
              statusLabel: requestLabel(status),
              showDivider: context.knobs.boolean(
                // Widgetbook knob name. hardcoded-ui-text: allow
                label: 'Show Divider',
                initialValue: true,
              ),
              onTap: () {},
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _reliabilityCard() => WidgetbookComponent(
    name: 'ReliabilityCard',
    useCases: [
      for (final state in ReliabilityState.values)
        WidgetbookUseCase(
          name: _variant(state),
          builder: (context) {
            final restricted = state == ReliabilityState.restricted;
            return ActionStage(
              width: _width(context, cardWidths),
              child: ReliabilityCard(
                state: state,
                title: reliabilityTitle,
                value: context.knobs.string(
                  // Widgetbook knob name. hardcoded-ui-text: allow
                  label: 'Value',
                  initialValue: restricted ? '40 %' : '90 %',
                ),
                meterValue: context.knobs.int.slider(
                  // Widgetbook knob name. hardcoded-ui-text: allow
                  label: 'Meter',
                  initialValue: restricted ? 4 : 9,
                  max: 10,
                ),
                description: context.knobs.string(
                  // Widgetbook knob name. hardcoded-ui-text: allow
                  label: 'Description',
                  initialValue: reliabilityDescription,
                ),
                actionLabel: reliabilityActions[state],
                onAction: () {},
              ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent _profileStats() => WidgetbookComponent(
    name: 'ProfileStats',
    useCases: [
      for (final rate in RateState.values)
        WidgetbookUseCase(
          name: _variant(rate),
          builder: (context) {
            final reputation = context.knobs.boolean(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Show Reputation',
              initialValue: true,
            );
            final note = context.knobs.boolean(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Show Cancellations Note',
              initialValue: true,
            );
            return ActionStage(
              width: _width(context, widths),
              child: ProfileStats(
                created: statsCreated,
                createdLabel: statsCreatedLabel,
                attended: statsAttended,
                attendedLabel: statsAttendedLabel,
                reputation: reputation
                    ? ProfileReputation(
                        rate: rate,
                        rateValue: statsRate,
                        rateMeterValue: statsRateMeter,
                        rateLabel: statsRateLabel,
                        rateNote: rate == RateState.pending
                            ? statsPendingNote
                            : null,
                        cancellations: statsCancellations,
                        cancellationsLabel: statsCancellationsLabel,
                        cancellationsNote: note ? statsCancellationsNote : null,
                      )
                    : null,
                howLabel: statsHow,
                onHow: () {},
              ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent _profileHeader() => WidgetbookComponent(
    name: 'ProfileHeader',
    useCases: [
      for (final view in ProfileView.values)
        WidgetbookUseCase(
          name: _variant(view),
          builder: (context) {
            final own = view == ProfileView.own;
            final photo = context.knobs.boolean(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Cover Photo',
            );
            final upload = own
                ? context.knobs.object.segmented(
                    // Widgetbook knob name. hardcoded-ui-text: allow
                    label: 'Upload',
                    options: ProfileUpload.values,
                    initialOption: ProfileUpload.none,
                    labelBuilder: _variant,
                  )
                : ProfileUpload.none;
            final showCommercial = context.knobs.boolean(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Show Commercial',
              initialValue: !own,
            );
            return ActionStage(
              width: _width(context, headerWidths),
              child: ProfileHeader(
                view: view,
                name: context.knobs.string(
                  // Widgetbook knob name. hardcoded-ui-text: allow
                  label: 'Name',
                  initialValue: personName,
                ),
                meta: context.knobs.string(
                  // Widgetbook knob name. hardcoded-ui-text: allow
                  label: 'Meta',
                  initialValue: headerMeta,
                ),
                commercialLabel: showCommercial ? commercial : null,
                cover: photo ? DataDisplayKnobs.photo : null,
                coverAlt: coverAlt,
                upload: upload,
                coverActionLabel: photo ? changeCover : addCover,
                onCoverTap: () {},
                onAvatarTap: () {},
                editLabel: edit,
                onEdit: () {},
                onSettings: () {},
                onBack: () {},
                onMore: () {},
              ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent _attendanceSummary() => WidgetbookComponent(
    name: 'AttendanceSummary',
    useCases: [
      WidgetbookUseCase(
        name: 'Default',
        builder: (context) {
          final hint = context.knobs.boolean(
            // Widgetbook knob name. hardcoded-ui-text: allow
            label: 'Show Hint',
            initialValue: true,
          );
          return ActionStage(
            width: _width(context, widths),
            child: AttendanceSummary(
              title: context.knobs.string(
                // Widgetbook knob name. hardcoded-ui-text: allow
                label: 'Title',
                initialValue: summaryTitle,
              ),
              hint: hint ? summaryHint : null,
            ),
          );
        },
      ),
    ],
  );
}
