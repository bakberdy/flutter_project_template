import 'package:design_system/design_system.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_knobs.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:design_system_widgetbook/src/base/common/data_display/data_display_knobs.dart';
import 'package:design_system_widgetbook/src/base/common/feedback/snackbar_stage.dart';
import 'package:design_system_widgetbook/src/base/common/feedback/status_use_cases.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Base / Common / Feedback`: progress, skeleton, banner, the status
/// components (`StatusUseCases`) and the snackbar, one use case per variant.
/// The snackbar shows in a stage of the chosen window width. Sample texts
/// are catalogue content, not app text.
abstract final class FeedbackFolder {
  static const String name = 'Feedback';

  /// Families in catalogue order.
  static const List<String> families = [
    'Progress',
    'Skeleton',
    'Banner',
    'StateView',
    'AnswerPage',
    'Illustration',
    'Snackbar',
  ];

  static const String progressLabel = 'Uploading photo';
  static const String bannerTitle = 'Confirm your phone';
  static const String bannerMessage =
      'Confirm your phone number to create orders.';
  static const String longText =
      'The profile changes could not be saved because the connection to '
      'the server was lost while the data was being sent';
  static const String primaryAction = 'Confirm';
  static const String secondaryAction = 'Later';
  static const String snackbarMessage = 'Operation message';
  static const String snackbarAction = 'Undo';
  static const String showSnackbar = 'Show again';

  /// Window widths of the snackbar stage: a narrow and a wide phone.
  static const List<double> snackbarWidths = [320, 430];

  /// The progress type and whether it is determinate.
  static const Map<String, (DsProgressType, bool)> progressVariants = {
    'Linear Determinate': (DsProgressType.linear, true),
    'Linear Indeterminate': (DsProgressType.linear, false),
    'Circular Determinate': (DsProgressType.circular, true),
    'Circular Indeterminate': (DsProgressType.circular, false),
  };

  /// The skeleton shapes, by use case name.
  static const Map<String, DsSkeletonType> skeletonVariants = {
    'Text': DsSkeletonType.text,
    'Avatar': DsSkeletonType.avatar,
    'Card': DsSkeletonType.card,
  };

  /// The banner tones, by use case name.
  static const Map<String, DsBannerTone> bannerVariants = {
    'Info': DsBannerTone.info,
    'Warning': DsBannerTone.warning,
    'Error': DsBannerTone.error,
    'Success': DsBannerTone.success,
    'Offline': DsBannerTone.offline,
  };

  /// `Tone` of `DsSnackbar`.
  static const Map<String, DsSnackbarTone> snackbarVariants = {
    'Neutral': DsSnackbarTone.neutral,
    'Info': DsSnackbarTone.info,
    'Success': DsSnackbarTone.success,
    'Warning': DsSnackbarTone.warning,
    'Error': DsSnackbarTone.error,
  };

  static WidgetbookFolder folder() => WidgetbookFolder(
    name: name,
    children: [
      _progress(),
      _skeleton(),
      _banner(),
      StatusUseCases.stateView(),
      StatusUseCases.answerPage(),
      StatusUseCases.illustration(),
      _snackbar(),
    ],
  );

  static WidgetbookComponent _progress() => WidgetbookComponent(
    name: 'Progress',
    useCases: [
      for (final MapEntry(key: variant, value: (type, determinate))
          in progressVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) {
            final value = context.knobs.double.slider(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Value',
              initialValue: 0.5,
              max: 1,
              divisions: 20,
              precision: 2,
            );
            final showPercent = DataDisplayKnobs.flag(
              context,
              // Widgetbook knob name. hardcoded-ui-text: allow
              'Show percent',
              initialValue: true,
            );
            return ActionStage(
              width: ActionKnobs.width(context),
              child: DsProgress(
                type: type,
                value: determinate ? value : null,
                valueLabel: showPercent
                    // Sample percent text. hardcoded-ui-text: allow
                    ? (determinate ? '${(value * 100).round()}%' : '…')
                    : null,
                semanticLabel: progressLabel,
              ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent _skeleton() => WidgetbookComponent(
    name: 'Skeleton',
    useCases: [
      for (final MapEntry(key: variant, value: type)
          in skeletonVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) => ActionStage(
            width: ActionKnobs.width(context),
            child: DsSkeleton(
              type: type,
              // Widgetbook knob name. hardcoded-ui-text: allow
              shimmer: DataDisplayKnobs.flag(context, 'Shimmer'),
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _banner() => WidgetbookComponent(
    name: 'Banner',
    useCases: [
      for (final MapEntry(key: variant, value: tone) in bannerVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) => ActionStage(
            width: ActionKnobs.width(context),
            child: DsBanner(
              tone: tone,
              layout: context.knobs.object.segmented(
                // Widgetbook knob name. hardcoded-ui-text: allow
                label: 'Layout',
                options: DsBannerLayout.values,
                labelBuilder: (value) => value.name,
              ),
              title: DataDisplayKnobs.text(context, bannerTitle, longText),
              // Widgetbook knob name. hardcoded-ui-text: allow
              message: DataDisplayKnobs.flag(context, 'Show message')
                  ? bannerMessage
                  : null,
              primaryActionLabel:
                  DataDisplayKnobs.flag(
                    context,
                    // Widgetbook knob name. hardcoded-ui-text: allow
                    'Show actions',
                    initialValue: true,
                  )
                  ? primaryAction
                  : null,
              onPrimaryAction: ActionKnobs.onPressed(context),
              secondaryActionLabel:
                  // Widgetbook knob name. hardcoded-ui-text: allow
                  DataDisplayKnobs.flag(context, 'Show secondary action')
                  ? secondaryAction
                  : null,
              onSecondaryAction: ActionKnobs.onPressed(context),
              // Widgetbook knob name. hardcoded-ui-text: allow
              onClose: DataDisplayKnobs.flag(context, 'Show close')
                  ? () {}
                  : null,
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _snackbar() => WidgetbookComponent(
    name: 'Snackbar',
    useCases: [
      for (final MapEntry(key: variant, value: tone)
          in snackbarVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) {
            final width = context.knobs.object.segmented(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Window width',
              options: snackbarWidths,
              labelBuilder: (value) => value.toStringAsFixed(0),
            );
            final message = DataDisplayKnobs.text(
              context,
              snackbarMessage,
              longText,
            );
            final showAction = DataDisplayKnobs.flag(
              context,
              // Widgetbook knob name. hardcoded-ui-text: allow
              'Show action',
              initialValue: true,
            );
            // Widgetbook knob name. hardcoded-ui-text: allow
            final showTimer = DataDisplayKnobs.flag(context, 'Show timer');
            return ActionStage(
              width: width,
              child: SnackbarStage(
                width: width,
                showLabel: showSnackbar,
                inputs: (tone, message, showAction, showTimer),
                onShow: (context) => DsSnackbar.show(
                  context,
                  message: message,
                  tone: tone,
                  actionLabel: showAction ? snackbarAction : null,
                  onAction: showAction ? () {} : null,
                  showTimer: showTimer,
                ),
              ),
            );
          },
        ),
    ],
  );
}
