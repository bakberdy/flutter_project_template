import 'package:design_system/design_system.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:design_system_widgetbook/src/base/common/data_display/data_display_knobs.dart';
import 'package:design_system_widgetbook/src/product/common/guest_wall_stage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Product / Common / Notifications`, `Messaging`, `Account`, `Auth` and
/// `Safety`: the components of page `04 — Product · Shared` (story 15b),
/// one use case per Figma variant. Sample texts are catalogue content in
/// the Figma copy (register «вы»; BRQ copy where the BRQ wins), not app
/// text.
abstract final class ProductMessagingAccount {
  static const List<String> families = [
    'NotificationItem',
    'MessageBubble',
    'MessageComposer',
    'AccountMenu',
    'OTPLimitDialog',
    'AuthHero',
    'LogoutOptions',
    'RegistrationWall',
    'GuestWall',
    'ReportForm',
    'BlockConfirmation',
  ];

  /// `Product / Common / Account`.
  static const List<String> accountFamilies = ['AccountMenu', 'LogoutOptions'];

  /// `Product / Common / Auth`.
  static const List<String> authFamilies = [
    'AuthHero',
    'OTPLimitDialog',
    'RegistrationWall',
    'GuestWall',
  ];

  /// `Product / Common / Messaging`.
  static const List<String> messagingFamilies = [
    'MessageBubble',
    'MessageComposer',
  ];

  /// `Product / Common / Notifications`.
  static const List<String> notificationsFamilies = ['NotificationItem'];

  /// `Product / Common / Safety`.
  static const List<String> safetyFamilies = [
    'ReportForm',
    'BlockConfirmation',
  ];

  /// Panels: Figma 560 and the narrowest 320.
  static const List<double> panelWidths = [560, 320];

  /// A guest wall page: a phone width and the narrowest 320; the page is as
  /// tall as a phone.
  static const List<double> wallPageWidths = [390, 320];
  static const double wallPageHeight = 720;

  /// Overlay contents: Figma 408 / 392 / 358 and the narrowest 320.
  static const List<double> sheetWidths = [408, 320];
  static const List<double> otpWidths = [392, 320];
  static const List<double> blockWidths = [358, 320];
  static const List<double> menuWidths = [320];

  static const String eventTitle = 'На Көк-Жайлау вместе';
  static const String notificationMessage =
      'Встреча начнётся через час. Организатор ждёт вашего ответа.';
  static const String notificationTime = '5 минут назад';

  /// Figma `Type` (and the BRQ-10 groups) → the title.
  static String notificationTitle(NotificationType type) => switch (type) {
    NotificationType.reminder => 'Подтвердите участие',
    NotificationType.update => 'Место сбора изменилось',
    NotificationType.invitation => 'Вас приглашают на встречу',
    NotificationType.request => 'Заявка одобрена',
    NotificationType.chat => 'Новое сообщение в чате',
    NotificationType.account => 'Вход с нового устройства',
  };

  static const String author = 'Айдана';
  static const String organizerLabel = 'Организатор';
  static const String message = 'Привет! Встречаемся у Медеу в 08:00.';
  static const String messageTime = '08:14';
  static const String retry = 'Отправить повторно';
  static const String removedMessage = 'Сообщение удалено модератором';
  static const String composerPlaceholder = 'Написать сообщение';
  static const String composerText = 'Буду у Медеу к восьми!';
  static const String chatClosed = 'Чат закрыт';
  static const String composerCounter = '2 014 / 2 000';

  static const String accountName = 'Баха Есентай';
  static const String accountPhone = '+7 707 123 45 67';
  static const List<String> accountRows = [
    'Мой профиль',
    'Мои встречи',
    'Сохранённое',
    'Уведомления',
    'Настройки',
    'Поддержка',
  ];
  static const String signOut = 'Выйти';
  static const String joinTitle = 'Присоединяйтесь к Example';
  static const String joinBody =
      'Войдите, чтобы создавать встречи и находить компанию.';
  static const String signIn = 'Войти';

  /// BRQ-01 R8 / A11: the exact retry time (Figma's "a minute" is not used).
  static const String otpTitle = 'Слишком много попыток';
  static const String otpMessage =
      'Новый код можно запросить через час. Уже отправленный код больше не '
      'действует.';
  static const String otpWaiting = 'Повторить через 59:12';
  static const String otpReady = 'Можно запросить новый код';
  static const String otpRetry = 'Повторить';
  static const String otpBack = 'Назад к вводу номера';

  static const String logoutHere = 'Только на этом устройстве';
  static const String logoutHereNote = 'На других устройствах вход сохранится';
  static const String logoutEverywhere = 'На всех устройствах';
  static const String logoutEverywhereNote = 'Понадобится войти заново везде';
  static const String cancel = 'Отмена';

  static const String register = 'Зарегистрироваться';
  static const String haveAccount = 'Уже есть аккаунт? Войти';
  static const String documents = 'Документы и правила';

  /// Figma `Context` → (title, description, benefits).
  static const Map<String, (String, String, List<String>)> wallContexts = {
    'Profile': (
      'Зарегистрируйтесь, чтобы открыть профиль',
      'Профили людей видны только участникам Example. Регистрация займёт пару '
          'минут.',
      [
        'Профили и статистика организаторов',
        'Запись на встречи и лист ожидания',
        'Чаты встреч и напоминания',
      ],
    ),
    'My profile': (
      'Создайте свой профиль',
      'С профилем можно записываться на встречи и проводить свои.',
      [
        'Профиль с обложкой и интересами',
        'Создание своих встреч',
        'Настройки, согласия и данные',
      ],
    ),
    'MyEvents': (
      'Здесь будут ваши встречи',
      'Зарегистрируйтесь — и встречи, на которые вы записались, появятся '
          'здесь вместе с их чатами.',
      [
        'Ваши записи и ваши встречи',
        'Чаты встреч',
        'Напоминания и подтверждение участия',
      ],
    ),
    'Notifications': (
      'Здесь будут уведомления',
      'После регистрации сюда придут изменения ваших встреч, ответы на '
          'заявки и обращения.',
      [
        'Перенос и отмена ваших встреч',
        'Ответы на заявки и обращения',
        'Приглашения на встречи',
      ],
    ),
  };

  static const String reportTitle = 'Пожаловаться';
  static const String reportSubject = 'Встреча «На Көк-Жайлау вместе»';
  static const String reportQuestion = 'Что произошло?';

  /// BRQ-11 R1 categories (catalogue sample). hardcoded-ui-text: allow
  static const List<ReportReason> reportReasons = [
    // hardcoded-ui-text: allow
    ReportReason(id: 'R11', label: 'Спам или реклама'),
    // hardcoded-ui-text: allow
    ReportReason(id: 'R6', label: 'Оскорбления или преследование'),
    // hardcoded-ui-text: allow
    ReportReason(id: 'R1', label: 'Угроза или опасное поведение'),
    // hardcoded-ui-text: allow
    ReportReason(id: 'R16', label: 'Другая причина'),
  ];
  static const String reportReasonError = 'Выберите причину обращения';
  static const String reportComment = 'Комментарий';
  static const String reportCommentHint =
      'Добавьте детали, которые помогут разобраться';
  static const String reportCommentHelper = 'От 20 до 1 000 символов';
  static const String reportScreenshots = 'Добавить скриншоты · до 3';
  static const String reportOffline = 'Это случилось на встрече офлайн';
  static const String reportOfflineNote =
      'Укажите дату — поле появится после отметки';
  static const String reportOfflineDate = 'Дата встречи';
  static const String reportContact = 'Example может связаться со мной';
  static const String reportContactNote = 'По номеру телефона из профиля';
  static const String reportBlock = 'Также заблокировать пользователя';
  static const String reportNote =
      'Не добавляйте лишние персональные данные. При жалобе на встречу офлайн '
      'человек может догадаться, кто её отправил.';
  static const String reportEmergency =
      'Если вам угрожает опасность сейчас, звоните 112';
  static const String reportCall = 'Позвонить 112';
  static const String reportSubmit = 'Отправить жалобу';
  static const String reportSentTitle = 'Жалоба отправлена';
  static const String reportSentBody =
      'Обращение поступило на рассмотрение. Спасибо, что помогаете делать '
      'сообщество лучше.';
  static const String reportSentDetails =
      'Номер обращения KZ-2026-000123 · ответ до 21 марта';
  static const String done = 'Готово';

  static const String blockName = 'Азамат С.';
  static const String blockConfirmTitle = 'Заблокировать пользователя?';
  static const String blockConfirmBody =
      'Пользователь не увидит ваши встречи и не сможет писать вам. '
      'Блокировку можно снять в настройках.';
  static const String blockedTitle = 'Пользователь заблокирован';
  static const String blockedBody =
      'Пользователь добавлен в список заблокированных. Управлять списком '
      'можно в настройках.';
  static const String blockAction = 'Заблокировать';
  static const String alsoReport = 'Также пожаловаться';

  static List<WidgetbookComponent> components() => [
    _notificationItem(),
    _messageBubble(),
    _messageComposer(),
    _accountMenu(),
    _otpLimitDialog(),
    _authHero(),
    _logoutOptions(),
    _registrationWall(),
    _guestWall(),
    _reportForm(),
    _blockConfirmation(),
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

  static bool _flag(BuildContext context, String label, {bool on = false}) =>
      context.knobs.boolean(label: label, initialValue: on);

  static WidgetbookComponent _notificationItem() => WidgetbookComponent(
    name: 'NotificationItem',
    useCases: [
      for (final type in NotificationType.values)
        WidgetbookUseCase(
          name: _variant(type),
          builder: (context) => ActionStage(
            width: _width(context, panelWidths),
            child: NotificationItem(
              type: type,
              title: notificationTitle(type),
              eventTitle: eventTitle,
              message: notificationMessage,
              time: notificationTime,
              // Widgetbook knob name. hardcoded-ui-text: allow
              read: _flag(context, 'Read'),
              onTap: () {},
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _messageBubble() => WidgetbookComponent(
    name: 'MessageBubble',
    useCases: [
      WidgetbookUseCase(
        name: 'Incoming',
        builder: (context) => ActionStage(
          width: _width(context, panelWidths),
          child: MessageBubble(
            direction: MessageDirection.incoming,
            author: author,
            // Widgetbook knob name. hardcoded-ui-text: allow
            authorLabel: _flag(context, 'Organizer') ? organizerLabel : null,
            message: context.knobs.string(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Message',
              initialValue: message,
            ),
            time: messageTime,
            onActions: () {},
          ),
        ),
      ),
      for (final delivery in MessageDelivery.values)
        WidgetbookUseCase(
          name: 'Outgoing ${_variant(delivery)}',
          builder: (context) => ActionStage(
            width: _width(context, panelWidths),
            child: MessageBubble(
              direction: MessageDirection.outgoing,
              message: context.knobs.string(
                // Widgetbook knob name. hardcoded-ui-text: allow
                label: 'Message',
                initialValue: message,
              ),
              time: messageTime,
              delivery: delivery,
              retryLabel: retry,
              onRetry: () {},
            ),
          ),
        ),
      WidgetbookUseCase(
        name: 'Outgoing Retry loading',
        builder: (context) => ActionStage(
          width: _width(context, panelWidths),
          child: MessageBubble(
            direction: MessageDirection.outgoing,
            message: context.knobs.string(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Message',
              initialValue: message,
            ),
            time: messageTime,
            delivery: MessageDelivery.sending,
            retryLabel: retry,
            onRetry: () {},
            retryLoading: true,
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Removed',
        builder: (context) => ActionStage(
          width: _width(context, panelWidths),
          child: const MessageBubble(
            direction: MessageDirection.incoming,
            author: author,
            message: removedMessage,
            time: messageTime,
            removed: true,
          ),
        ),
      ),
    ],
  );

  static WidgetbookComponent _messageComposer() => WidgetbookComponent(
    name: 'MessageComposer',
    useCases: [
      for (final (name, text, sending, enabled) in const [
        ('Empty', '', false, true),
        ('Text', composerText, false, true),
        ('Sending', composerText, true, true),
        ('Disabled', '', false, false),
      ])
        WidgetbookUseCase(
          name: name,
          builder: (context) => ActionStage(
            width: _width(context, panelWidths),
            child: _ComposerHost(
              key: ValueKey(name),
              text: text,
              sending: sending,
              enabled: enabled,
              // Widgetbook knob name. hardcoded-ui-text: allow
              showCounter: _flag(context, 'Counter over the limit'),
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _accountMenu() => WidgetbookComponent(
    name: 'AccountMenu',
    useCases: [
      WidgetbookUseCase(
        name: 'Signed In',
        builder: (context) => ActionStage(
          width: _width(context, menuWidths),
          child: AccountMenu.signedIn(
            name: accountName,
            detail: accountPhone,
            // Widgetbook knob name. hardcoded-ui-text: allow
            avatar: _flag(context, 'Photo') ? DataDisplayKnobs.photo : null,
            items: [
              for (final (index, label) in accountRows.indexed)
                AccountMenuItem(
                  label: label,
                  count: index == 3 ? 3 : null,
                  onTap: () {},
                ),
            ],
            signOutLabel: signOut,
            onSignOut: () {},
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Signed Out',
        builder: (context) => ActionStage(
          width: _width(context, menuWidths),
          child: AccountMenu.signedOut(
            title: joinTitle,
            body: joinBody,
            signInLabel: signIn,
            onSignIn: () {},
          ),
        ),
      ),
    ],
  );

  static WidgetbookComponent _otpLimitDialog() => WidgetbookComponent(
    name: 'OTPLimitDialog',
    useCases: [
      for (final layout in OtpLimitLayout.values)
        WidgetbookUseCase(
          name: _variant(layout),
          builder: (context) {
            // Widgetbook knob name. hardcoded-ui-text: allow
            final ready = _flag(context, 'Ready');
            return ActionStage(
              width: _width(context, otpWidths),
              child: layout == OtpLimitLayout.panel
                  ? OtpLimitDialog(
                      title: otpTitle,
                      message: otpMessage,
                      timer: ready ? otpReady : otpWaiting,
                      ready: ready,
                      retryLabel: otpRetry,
                      onRetry: () {},
                      backLabel: otpBack,
                      onBack: () {},
                    )
                  // DsDialog gives the title and actions.
                  : OtpLimitDialog(
                      layout: layout,
                      message: otpMessage,
                      timer: ready ? otpReady : otpWaiting,
                      ready: ready,
                    ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent _authHero() => WidgetbookComponent(
    name: 'AuthHero',
    useCases: [
      WidgetbookUseCase(
        name: 'Default',
        builder: (context) => ActionStage(
          width: _width(context, otpWidths),
          child: const AuthHero(),
        ),
      ),
    ],
  );

  static WidgetbookComponent _logoutOptions() => WidgetbookComponent(
    name: 'LogoutOptions',
    useCases: [
      WidgetbookUseCase(
        name: 'Default',
        builder: (context) => ActionStage(
          width: _width(context, sheetWidths),
          child: LogoutOptions(
            thisDeviceLabel: logoutHere,
            thisDeviceDescription: logoutHereNote,
            onThisDevice: () {},
            allDevicesLabel: logoutEverywhere,
            allDevicesDescription: logoutEverywhereNote,
            onAllDevices: () {},
            cancelLabel: cancel,
            onCancel: () {},
          ),
        ),
      ),
    ],
  );

  static WidgetbookComponent _registrationWall() => WidgetbookComponent(
    name: 'RegistrationWall',
    useCases: [
      for (final MapEntry(key: name, value: (title, description, benefits))
          in wallContexts.entries)
        WidgetbookUseCase(
          name: name,
          builder: (context) => ActionStage(
            width: _width(context, sheetWidths),
            child: RegistrationWall(
              title: title,
              description: description,
              benefits: [
                for (final benefit in benefits)
                  (icon: DsIcons.person, label: benefit),
              ],
              registerLabel: register,
              onRegister: () {},
              signInLabel: haveAccount,
              onSignIn: () {},
              documentsLabel: documents,
              onDocuments: () {},
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _guestWall() => WidgetbookComponent(
    name: 'GuestWall',
    useCases: [
      for (final (name, showBackBar) in const [
        ('Tab', false),
        ('Full page', true),
      ])
        WidgetbookUseCase(
          name: name,
          builder: (context) {
            final (title, description, benefits) = wallContexts.entries
                .firstWhere((entry) => entry.key == 'MyEvents')
                .value;
            return ActionStage(
              width: _width(context, wallPageWidths),
              child: SizedBox(
                height: wallPageHeight,
                child: GuestWallStage(
                  child: GuestWall(
                    title: title,
                    description: description,
                    benefits: [
                      for (final benefit in benefits)
                        (icon: DsIcons.person, label: benefit),
                    ],
                    destination: const PendingDestination.tab(
                      ClientMainTab.myEvents,
                    ),
                    showBackBar: showBackBar,
                  ),
                ),
              ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent _reportForm() => WidgetbookComponent(
    name: 'ReportForm',
    useCases: [
      WidgetbookUseCase(
        name: 'Form',
        builder: (context) {
          // Widgetbook knob names. hardcoded-ui-text: allow
          final error = _flag(context, 'Reason error');
          // hardcoded-ui-text: allow
          final submitting = _flag(context, 'Submitting');
          // hardcoded-ui-text: allow
          final block = _flag(context, 'Show Block');
          // hardcoded-ui-text: allow
          final emergency = _flag(context, 'Emergency hint');
          return ActionStage(
            width: _width(context, panelWidths),
            // The form is taller than the catalogue viewport.
            child: SingleChildScrollView(
              child: _ReportFormHost(
                reasonError: error,
                submitting: submitting,
                showBlock: block,
                emergency: emergency,
              ),
            ),
          );
        },
      ),
      WidgetbookUseCase(
        name: 'Sent',
        builder: (context) => ActionStage(
          width: _width(context, panelWidths),
          child: ReportSent(
            title: reportSentTitle,
            body: reportSentBody,
            details: reportSentDetails,
            doneLabel: done,
            onDone: () {},
          ),
        ),
      ),
    ],
  );

  static WidgetbookComponent _blockConfirmation() => WidgetbookComponent(
    name: 'BlockConfirmation',
    useCases: [
      for (final status in BlockStatus.values)
        WidgetbookUseCase(
          name: _variant(status),
          builder: (context) {
            final confirm = status == BlockStatus.confirm;
            return ActionStage(
              width: _width(context, blockWidths),
              child: BlockConfirmation(
                status: status,
                title: confirm ? blockConfirmTitle : blockedTitle,
                name: blockName,
                body: confirm ? blockConfirmBody : blockedBody,
                confirmLabel: blockAction,
                onConfirm: () {},
                // Widgetbook knob name. hardcoded-ui-text: allow
                blocking: _flag(context, 'Blocking'),
                cancelLabel: cancel,
                onCancel: () {},
                doneLabel: done,
                onDone: () {},
                reportLabel: alsoReport,
                onReport: () {},
              ),
            );
          },
        ),
    ],
  );
}

/// Owns the composer's text for a use case.
class _ComposerHost extends StatefulWidget {
  const _ComposerHost({
    required this.text,
    required this.sending,
    required this.enabled,
    required this.showCounter,
    super.key,
  });

  final String text;
  final bool sending;
  final bool enabled;
  final bool showCounter;

  @override
  State<_ComposerHost> createState() => _ComposerHostState();
}

class _ComposerHostState extends State<_ComposerHost> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.text,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MessageComposer(
    controller: _controller,
    placeholder: ProductMessagingAccount.composerPlaceholder,
    disabledReason: ProductMessagingAccount.chatClosed,
    onSend: _controller.clear,
    sending: widget.sending,
    enabled: widget.enabled,
    counterText: widget.showCounter
        ? ProductMessagingAccount.composerCounter
        : null,
    counterError: widget.showCounter,
  );
}

/// Holds the values of the report form use case.
class _ReportFormHost extends StatefulWidget {
  const _ReportFormHost({
    required this.reasonError,
    required this.submitting,
    required this.showBlock,
    required this.emergency,
  });

  final bool reasonError;
  final bool submitting;
  final bool showBlock;
  final bool emergency;

  @override
  State<_ReportFormHost> createState() => _ReportFormHostState();
}

class _ReportFormHostState extends State<_ReportFormHost> {
  String? _reason;
  bool _offline = false;
  bool _contact = false;
  bool _block = false;

  @override
  Widget build(BuildContext context) {
    final availability = widget.submitting
        ? DsFieldAvailability.disabled
        : DsFieldAvailability.enabled;
    return ReportForm(
      title: ProductMessagingAccount.reportTitle,
      subject: ProductMessagingAccount.reportSubject,
      reasonsTitle: ProductMessagingAccount.reportQuestion,
      reasons: ProductMessagingAccount.reportReasons,
      selectedReasonId: _reason,
      onReasonChanged: (id) => setState(() => _reason = id),
      reasonError: widget.reasonError
          ? ProductMessagingAccount.reportReasonError
          : null,
      comment: DsTextArea(
        label: ProductMessagingAccount.reportComment,
        placeholder: ProductMessagingAccount.reportCommentHint,
        helperText: ProductMessagingAccount.reportCommentHelper,
        maxLength: 1000,
        availability: availability,
      ),
      screenshotsLabel: ProductMessagingAccount.reportScreenshots,
      onAddScreenshots: () {},
      offlineLabel: ProductMessagingAccount.reportOffline,
      offlineDescription: ProductMessagingAccount.reportOfflineNote,
      offline: _offline,
      onOfflineChanged: (value) => setState(() => _offline = value),
      offlineDate: DsTextField(
        label: ProductMessagingAccount.reportOfflineDate,
        availability: availability,
      ),
      contactLabel: ProductMessagingAccount.reportContact,
      contactDescription: ProductMessagingAccount.reportContactNote,
      contact: _contact,
      onContactChanged: (value) => setState(() => _contact = value),
      blockLabel: widget.showBlock ? ProductMessagingAccount.reportBlock : null,
      block: _block,
      onBlockChanged: (value) => setState(() => _block = value),
      note: ProductMessagingAccount.reportNote,
      emergencyTitle: widget.emergency
          ? ProductMessagingAccount.reportEmergency
          : null,
      emergencyActionLabel: ProductMessagingAccount.reportCall,
      onEmergencyAction: () {},
      submitLabel: ProductMessagingAccount.reportSubmit,
      onSubmit: () {},
      cancelLabel: ProductMessagingAccount.cancel,
      onCancel: () {},
      submitting: widget.submitting,
    );
  }
}
