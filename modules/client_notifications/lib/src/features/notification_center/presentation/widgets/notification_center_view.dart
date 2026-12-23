import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_notifications/src/common/domain/entities/notification_target.dart';
import 'package:client_notifications/src/common/presentation/extensions/client_notifications_context_x.dart';
import 'package:client_notifications/src/common/presentation/extensions/notification_failure_text_x.dart';
import 'package:client_notifications/src/common/presentation/helpers/notification_kind_label.dart';
import 'package:client_notifications/src/features/notification_center/domain/entities/app_notification.dart';
import 'package:client_notifications/src/features/notification_center/domain/usecases/watch_received_pushes_use_case.dart';
import 'package:client_notifications/src/features/notification_center/presentation/blocs/notification_center_bloc.dart';
import 'package:client_notifications/src/features/notification_center/presentation/helpers/notification_format.dart';
import 'package:clock/clock.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The Notifications tab of a signed-in user: newest first, grouped Today /
/// Earlier, unread highlighted, read page by page as the list is scrolled. A
/// tap marks the item read and opens its target. [banner] (the push
/// explanation or denied banner) sits above the list. A push received while
/// the center is open reloads it, and so does a new interface language: the
/// data source writes the texts. Every unread count it reads goes to
/// [onUnreadRead].
class NotificationCenterView extends StatelessWidget {
  const NotificationCenterView({
    required this.userId,
    required this.pathForTarget,
    required this.onUnreadRead,
    this.banner,
    super.key,
  });

  final String userId;
  final void Function(int unread) onUnreadRead;

  /// The path of the screen a notification target opens; null when the target
  /// leads nowhere. The app knows its screens, the module does not.
  final String? Function(NotificationTarget target) pathForTarget;
  final Widget? banner;

  @override
  Widget build(BuildContext context) {
    final languageCode = context.l10n.localeName;
    return BlocProvider(
      key: ValueKey(userId),
      create: (context) =>
          context.di<NotificationCenterBloc>(param1: userId)
            ..add(NotificationCenterStarted(languageCode: languageCode)),
      child: InterfaceLanguageListener(
        onChanged: (context, languageCode) =>
            context.read<NotificationCenterBloc>().add(
              NotificationCenterRefreshed(languageCode: languageCode),
            ),
        // Opened again: the list and the tab badge are read anew.
        child: ScreenReturnListener(
          onReturn: (context) => context.read<NotificationCenterBloc>().add(
            NotificationCenterRefreshed(
              languageCode: context.l10n.localeName,
              silent: true,
            ),
          ),
          child: _ReloadOnPush(
            child:
                BlocListener<NotificationCenterBloc, NotificationCenterState>(
                  listenWhen: (previous, current) =>
                      previous.unreadReads != current.unreadReads,
                  listener: (context, state) {
                    final unread = state.unread;
                    if (unread != null) onUnreadRead(unread);
                  },
                  child: _CenterBody(
                    pathForTarget: pathForTarget,
                    banner: banner,
                  ),
                ),
          ),
        ),
      ),
    );
  }
}

/// Reloads the list when a push arrives while the app is open.
class _ReloadOnPush extends StatefulWidget {
  const _ReloadOnPush({required this.child});

  final Widget child;

  @override
  State<_ReloadOnPush> createState() => _ReloadOnPushState();
}

class _ReloadOnPushState extends State<_ReloadOnPush> {
  late final StreamSubscription<void> _pushes;

  @override
  void initState() {
    super.initState();
    _pushes = context
        .di<WatchReceivedPushesUseCase>()
        .connect(const NoParams())
        .listen((_) => _reload());
  }

  @override
  void dispose() {
    unawaited(_pushes.cancel());
    super.dispose();
  }

  void _reload() {
    if (!mounted) return;
    context.read<NotificationCenterBloc>().add(
      NotificationCenterRefreshed(languageCode: context.l10n.localeName),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _CenterBody extends StatelessWidget with UiFailureHandlerMixin {
  const _CenterBody({required this.pathForTarget, this.banner});

  final String? Function(NotificationTarget target) pathForTarget;
  final Widget? banner;

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<NotificationCenterBloc, NotificationCenterState>(
        listenWhen: (previous, current) =>
            (previous.opening != current.opening && current.opening != null) ||
            (previous.markAllFailure == null && current.markAllFailure != null),
        listener: (context, state) {
          if (state.markAllFailure case final failure?) {
            unawaited(
              handleFailure(
                failure,
                context,
                message: failure.notificationActionMessage(
                  context,
                  action: context.l10n.notificationsMarkAllFailed,
                ),
              ),
            );
            context.read<NotificationCenterBloc>().add(
              const NotificationMarkAllNoticeShown(),
            );
          }
          final target = state.opening;
          if (target == null) return;
          final path = pathForTarget(target);
          if (path != null) unawaited(context.router.pushPath(path));
          context.read<NotificationCenterBloc>().add(
            const NotificationOpenHandled(),
          );
        },
        builder: (context, state) => SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, constraints) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // The header and the banners scroll within their share, so at
                // large text they never push the list off the screen.
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight:
                        constraints.maxHeight *
                        (context.dsWindowSize.short
                            ? _shortTopShare
                            : _topShare),
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Header(markAllButton: state.markAllButton),
                        ?banner,
                        if (state.list.fromCache)
                          DsBanner(
                            title: context.l10n.notificationsOfflineBanner,
                            tone: DsBannerTone.offline,
                            layout: DsBannerLayout.fullWidth,
                          ),
                      ],
                    ),
                  ),
                ),
                Expanded(child: _Content(state: state)),
              ],
            ),
          ),
        ),
      );
}

/// The most of the height the header and the banners take; the list keeps
/// the rest.
const double _topShare = 0.6;

/// [_topShare] in a short window (a phone in landscape), where the list
/// would otherwise keep too few rows.
const double _shortTopShare = 0.4;

class _Header extends StatelessWidget {
  const _Header({required this.markAllButton});

  final ButtonStatus markAllButton;

  @override
  Widget build(BuildContext context) {
    final actions = _HeaderActions(
      markAllButton: markAllButton,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        DsSpacing.spacing16,
        DsSpacing.spacing12,
        DsSpacing.spacing8,
        DsSpacing.spacing8,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) =>
            _stacks(
              context,
              constraints.maxWidth,
              markAllButton != ButtonStatus.disabled,
            )
            // The actions move under the title, at the end edge, at large
            // text on a phone width (200 %) and when the title and
            // the whole mark-all label do not fit on one line (Kazakh).
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _HeaderTitle(),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: actions,
                  ),
                ],
              )
            // The title keeps its natural width and the actions take the
            // rest, pinned to the end edge.
            : Row(
                children: [
                  const _HeaderTitle(),
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: actions,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  bool _stacks(BuildContext context, double maxWidth, bool hasMarkAll) {
    final scaler = MediaQuery.textScalerOf(context);
    // On a phone width large text stacks the header; a wider window keeps
    // the row as long as it fits.
    if (context.dsWindowSize.isCompact &&
        scaler.scale(1) >= _stackedTextScale) {
      return true;
    }
    double widthOf(String text, TextStyle? style) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: Directionality.of(context),
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      final width = painter.width;
      painter.dispose();
      return width;
    }

    final title = widthOf(
      context.l10n.notificationsTitle,
      context.dsText.headlineSmall,
    );
    final markAll = hasMarkAll
        ? widthOf(
                context.l10n.notificationsMarkAllRead,
                context.dsText.labelLarge,
              ) +
              2 * DsSpacing.spacing16
        : 0;
    return title + markAll + DsSize.buttonMedium > maxWidth;
  }
}

/// Text scale from which the header actions stack under the title.
const double _stackedTextScale = 1.5;

class _HeaderTitle extends StatelessWidget {
  const _HeaderTitle();

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      context.l10n.notificationsTitle,
      style: context.dsText.headlineSmall,
    ),
  );
}

class _HeaderActions extends StatelessWidget {
  const _HeaderActions({required this.markAllButton});

  final ButtonStatus markAllButton;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      // Nothing to read, nothing to offer. The label ellipsizes rather than
      // overflow the line.
      if (markAllButton != ButtonStatus.disabled)
        Flexible(
          child: DsButton(
            label: context.l10n.notificationsMarkAllRead,
            type: DsButtonType.text,
            size: DsButtonSize.small,
            expand: false,
            loading: markAllButton.isLoading,
            onPressed: markAllButton.isEnabled
                ? () => context.read<NotificationCenterBloc>().add(
                    const NotificationsMarkAllPressed(),
                  )
                : null,
          ),
        ),
      DsIconButton(
        icon: DsIcons.settings,
        semanticLabel: context.l10n.notificationSettingsOpen,
        type: DsButtonType.text,
        onPressed: () => unawaited(
          context.router.pushPath(ClientNotificationsPaths.settings),
        ),
      ),
    ],
  );
}

class _Content extends StatelessWidget {
  const _Content({required this.state});

  final NotificationCenterState state;

  @override
  Widget build(BuildContext context) {
    switch (state.status) {
      case InitialStateStatus() || LoadingStateStatus():
        return const Center(
          child: DsProgress(type: DsProgressType.circular),
        );
      case ErrorStateStatus(:final failure):
        return Center(
          child: DsStateView(
            illustration: failure is NoConnectionFailure
                ? StatusIllustration.offline
                : StatusIllustration.serverError,
            title: context.l10n.notificationsLoadFailedTitle,
            description: failure.messageTextOrDefault(context),
            actionLabel: context.l10n.notificationsRetry,
            onAction: () => context.read<NotificationCenterBloc>().add(
              NotificationCenterRetried(languageCode: context.l10n.localeName),
            ),
            actionLoading: state.retryButton.isLoading,
          ),
        );
      case SuccessStateStatus():
        if (state.list.items.isEmpty) {
          return _PullToRefresh(
            builder: (physics) => LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                physics: physics,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Center(
                    child: DsStateView(
                      illustration: StatusIllustration.empty,
                      title: context.l10n.notificationsEmptyTitle,
                      description: context.l10n.notificationsEmptyDescription,
                    ),
                  ),
                ),
              ),
            ),
          );
        }
        return _Groups(state: state);
    }
  }
}

class _Groups extends StatelessWidget {
  const _Groups({required this.state});

  final NotificationCenterState state;

  @override
  Widget build(BuildContext context) {
    final now = clock.now();
    final today = state.list.today(now);
    final earlier = state.list.earlier(now);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final rows = <Widget>[
      if (today.isNotEmpty) ...[
        _GroupTitle(context.l10n.notificationsToday),
        for (final item in today) _Row(item: item, now: now, locale: locale),
      ],
      if (earlier.isNotEmpty) ...[
        _GroupTitle(context.l10n.notificationsEarlier),
        for (final item in earlier) _Row(item: item, now: now, locale: locale),
      ],
    ];
    return _PullToRefresh(
      builder: (physics) => NotificationListener<ScrollNotification>(
        // The next page is read a little before the end of the list.
        onNotification: (notification) {
          final metrics = notification.metrics;
          if (state.nextPageButton.isEnabled &&
              metrics.extentAfter < _nextPageDistance) {
            context.read<NotificationCenterBloc>().add(
              NotificationNextPageRequested(
                languageCode: context.l10n.localeName,
              ),
            );
          }
          return false;
        },
        child: ListView(
          physics: physics,
          // The list runs under the floating main navigation; the inset lets
          // its end scroll above the bar.
          padding: EdgeInsets.only(
            bottom: DsSpacing.spacing24 + MediaQuery.paddingOf(context).bottom,
          ),
          children: [
            ...rows,
            if (state.nextPageStatus.isLoading)
              const Padding(
                padding: EdgeInsets.all(DsSpacing.spacing16),
                child: Center(child: DsProgress(type: DsProgressType.circular)),
              ),
            if (state.nextPageStatus.isError)
              Padding(
                padding: const EdgeInsets.all(DsSpacing.spacing16),
                child: DsButton(
                  label: context.l10n.notificationsLoadMore,
                  type: DsButtonType.text,
                  expand: false,
                  loading: state.loadMoreButton.isLoading,
                  onPressed: state.loadMoreButton.isEnabled
                      ? () => context.read<NotificationCenterBloc>().add(
                          NotificationLoadMorePressed(
                            languageCode: context.l10n.localeName,
                          ),
                        )
                      : null,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// How far from the end of the list the next page is read, in pixels.
const double _nextPageDistance = 400;

/// Pull to refresh of the list; the spinner opens below the header. The
/// reload has no loading flag, so the spinner ends with the next state, or
/// after [_refreshTimeout] when there is none.
class _PullToRefresh extends StatelessWidget {
  const _PullToRefresh({required this.builder});

  final Widget Function(ScrollPhysics physics) builder;

  @override
  Widget build(BuildContext context) => DsRefreshIndicator(
    onRefresh: () async {
      final bloc = context.read<NotificationCenterBloc>()
        ..add(
          NotificationCenterRefreshed(languageCode: context.l10n.localeName),
        );
      await bloc.stream.first.timeout(
        _refreshTimeout,
        onTimeout: () => bloc.state,
      );
    },
    child: builder(
      AlwaysScrollableScrollPhysics(
        parent: ScrollConfiguration.of(context).getScrollPhysics(context),
      ),
    ),
  );
}

const Duration _refreshTimeout = Duration(seconds: 3);

class _GroupTitle extends StatelessWidget {
  const _GroupTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      DsSpacing.spacing16,
      DsSpacing.spacing12,
      DsSpacing.spacing16,
      DsSpacing.spacing4,
    ),
    child: Semantics(
      header: true,
      child: Text(
        title,
        style: context.dsText.labelLarge?.copyWith(
          color: context.dsColors.onSurfaceVariant,
        ),
      ),
    ),
  );
}

class _Row extends StatelessWidget {
  const _Row({required this.item, required this.now, required this.locale});

  final AppNotification item;
  final DateTime now;
  final String locale;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: DsSpacing.spacing8,
      vertical: DsSpacing.spacing4,
    ),
    child: NotificationItem(
      type: item.kind.glyph,
      typeLabel: notificationKindLabel(context.l10n, item.kind),
      title: item.title,
      message: item.message,
      time: notificationTimeLabel(item, now, locale),
      read: item.isRead,
      onTap: () => unawaited(
        Future<void>.sync(
          () => context.read<NotificationCenterBloc>().add(
            NotificationTapped(item),
          ),
        ),
      ),
    ),
  );
}
