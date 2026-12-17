import 'package:client_auth/client_auth.dart';
import 'package:client_profile/client_profile.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_knobs.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:design_system_widgetbook/src/base/common/data_display/data_display_knobs.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:widgetbook/widgetbook.dart';

/// The status components of `Base / Common / Feedback`: `Shared/StateView`,
/// `Shared/AnswerPage` and `Shared/Illustration/Status` of page
/// `01 — Base · Shared`, one use case per Figma variant. Sample texts are
/// the Figma defaults, catalogue content, not app text.
abstract final class StatusUseCases {
  static const String stateViewTitle = 'Пока нет встреч';
  static const String stateViewDescription =
      'Попробуй изменить дату или выбрать другие категории.';
  static const String stateViewAction = 'Изменить фильтры';
  static const String answerTitle = 'Результат операции';
  static const String answerDescription =
      'Подробности результата и дальнейшие действия.';
  static const String answerDetails = 'Дополнительная информация';
  static const String answerPrimary = 'Продолжить';
  static const String answerSecondary = 'На главную';
  static const String longText =
      'Не удалось загрузить данные профиля, потому что соединение с '
      'сервером прервалось во время отправки запроса';

  /// Height of the AnswerPage stage: the Figma default frame (390 × 844).
  static const double answerPageStageHeight = 844;

  /// Figma `Type` of `Shared/StateView`.
  static const Map<String, StatusIllustration> stateViewVariants = {
    'Empty': StatusIllustration.empty,
    'Error': StatusIllustration.serverError,
    'Offline': StatusIllustration.offline,
    'No Permission': StatusIllustration.locationOff,
  };

  /// Figma `Status` of `Shared/AnswerPage`.
  static const Map<String, DsAnswerPageStatus> answerPageVariants = {
    'Success': DsAnswerPageStatus.success,
    'Error': DsAnswerPageStatus.error,
    'Empty': DsAnswerPageStatus.empty,
    'Offline': DsAnswerPageStatus.offline,
    'Loading': DsAnswerPageStatus.loading,
  };

  /// The default illustration of each `Shared/AnswerPage` status; the design
  /// system holds none, so the catalogue supplies it like a screen does.
  static const Map<DsAnswerPageStatus, StatusIllustration>
  answerPageIllustrations = {
    DsAnswerPageStatus.success: StatusIllustration.success,
    DsAnswerPageStatus.error: StatusIllustration.error,
    DsAnswerPageStatus.empty: StatusIllustration.empty,
    DsAnswerPageStatus.offline: StatusIllustration.offline,
  };

  /// Every scene of `Shared/Illustration/Status`, in the Figma order, with
  /// its Figma `Type`: 16 generic scenes of `shared` and the three that one
  /// feature module owns.
  static const List<(String, DsIllustrationArt)> scenes = [
    ('Success', StatusIllustration.success),
    ('Warning', StatusIllustration.warning),
    ('Error', StatusIllustration.error),
    ('Info', StatusIllustration.info),
    ('Pending', StatusIllustration.pending),
    ('Offline', StatusIllustration.offline),
    ('Server Error', StatusIllustration.serverError),
    ('Empty', StatusIllustration.empty),
    ('Not Found', StatusIllustration.notFound),
    ('Celebrate', StatusIllustration.celebrate),
    ('Age Restricted', StatusIllustration.ageRestricted),
    ('Blocked', AccountStatusIllustration.blocked),
    ('Update Required', AppUpdateIllustration.updateRequired),
    ('Invite Invalid', StatusIllustration.inviteInvalid),
    ('Rate Limited', StatusIllustration.rateLimited),
    ('Deleting', AccountStatusIllustration.deleting),
    ('Location Off', StatusIllustration.locationOff),
    ('Camera Off', StatusIllustration.cameraOff),
    ('Photos Off', StatusIllustration.photosOff),
  ];

  /// Illustration widths: the Figma component and the StateView size.
  static const List<double> illustrationWidths = [
    DsSize.illustrationWidth,
    DsSize.stateViewIllustrationWidth,
  ];

  static WidgetbookComponent stateView() => WidgetbookComponent(
    name: 'StateView',
    useCases: [
      for (final MapEntry(key: variant, value: scene)
          in stateViewVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) {
            final long = DataDisplayKnobs.text(context, 'Short', 'Long');
            return ActionStage(
              width: ActionKnobs.width(context),
              child: DsStateView(
                illustration: scene,
                title: long == 'Short' ? stateViewTitle : longText,
                description: long == 'Short' ? stateViewDescription : longText,
                actionLabel:
                    DataDisplayKnobs.flag(
                      context,
                      // Widgetbook knob name. hardcoded-ui-text: allow
                      'Show action',
                      initialValue: true,
                    )
                    ? stateViewAction
                    : null,
                onAction: () {},
              ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent answerPage() => WidgetbookComponent(
    name: 'AnswerPage',
    useCases: [
      for (final MapEntry(key: variant, value: status)
          in answerPageVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) {
            final loading = status == DsAnswerPageStatus.loading;
            final long = DataDisplayKnobs.text(context, 'Short', 'Long');
            // Status=Loading has no actions: no action knobs.
            final showActions =
                !loading &&
                DataDisplayKnobs.flag(
                  context,
                  // Widgetbook knob name. hardcoded-ui-text: allow
                  'Show actions',
                  initialValue: true,
                );
            final showSecondary =
                showActions &&
                DataDisplayKnobs.flag(
                  context,
                  // Widgetbook knob name. hardcoded-ui-text: allow
                  'Show secondary action',
                  initialValue: true,
                );
            return ActionStage(
              width: ActionKnobs.width(context),
              child: SizedBox(
                height: answerPageStageHeight,
                child: DsAnswerPage(
                  status: status,
                  illustration: answerPageIllustrations[status],
                  title: long == 'Short' ? answerTitle : longText,
                  description: long == 'Short' ? answerDescription : longText,
                  // Widgetbook knob name. hardcoded-ui-text: allow
                  details: DataDisplayKnobs.flag(context, 'Show details')
                      ? answerDetails
                      : null,
                  primaryActionLabel: showActions ? answerPrimary : null,
                  onPrimaryAction: showActions ? () {} : null,
                  secondaryActionLabel: showSecondary ? answerSecondary : null,
                  onSecondaryAction: showSecondary ? () {} : null,
                ),
              ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent illustration() => WidgetbookComponent(
    name: 'Illustration',
    useCases: [
      for (final (name, scene) in scenes)
        WidgetbookUseCase(
          name: name,
          builder: (context) => ActionStage(
            width: DsSize.referenceWidthMobile,
            child: DsIllustration(
              scene,
              width: context.knobs.object.segmented(
                // Widgetbook knob name. hardcoded-ui-text: allow
                label: 'Width',
                options: illustrationWidths,
                labelBuilder: (value) => value.toStringAsFixed(0),
              ),
            ),
          ),
        ),
    ],
  );
}
