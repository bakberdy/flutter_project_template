library;

export 'gen/l10n/client_notifications_localizations.dart';
export 'src/common/config/di/client_notifications_data_sources.dart';
export 'src/common/config/di/client_notifications_di.dart';
export 'src/common/config/di/client_notifications_di.module.dart';
export 'src/common/config/router/client_notifications_router.dart';
export 'src/common/domain/entities/notification_target.dart'
    show NotificationTarget;
export 'src/features/notification_badge/presentation/widgets/notification_badge_sync.dart';
export 'src/features/notification_badge/presentation/widgets/notifications_badge.dart';
export 'src/features/notification_center/presentation/blocs/notification_center_bloc.dart';
export 'src/features/notification_center/presentation/widgets/notification_center_view.dart';
export 'src/features/notification_center/presentation/widgets/notifications_guest_wall.dart';
export 'src/features/push_messages/presentation/widgets/push_host.dart';
export 'src/features/push_permission/presentation/widgets/push_prompt_banner.dart';
export 'src/features/push_token/domain/push_token_domain.dart'
    show UnregisterPushTokenUseCase;
