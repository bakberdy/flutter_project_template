# client_notifications

The notification center, the notification settings and the push port.

The package follows `docs/architecture/feature-module-structure.md`.
Localization and generated module assets are available internally through
`context.l10n` and `context.assets`. Internal context, assets, constants and
navigation paths must not be exported from the package barrel.

## Data sources

The features talk to Dart interfaces in `data/datasources/`. The module ships
no implementation of them: the app registers its own in the dependency
injection (the module lists them in `clientNotificationsRemoteDataSources`,
and the app refuses to start while one is missing). Each interface documents
what a real implementation must do, return and throw. For tests,
`packages/client_test_support` holds an in-memory sample of each.

| Interface | Sample (tests only) | Purpose |
| --- | --- | --- |
| `NotificationDataSource` | `SampleNotificationDataSource` | list with paging, read one, read all, unread count |
| `NotificationSettingsDataSource` | `SampleNotificationSettingsDataSource` | which kinds of notification are on |
| `PushTokenDataSource` | `SamplePushTokenDataSource` | registers the push token of this device |

Every sample has `calls` (a `SampleCalls`) to add a delay, hold a call or
fail the next one, which is how tests exercise the screens.

## Kinds and targets

`NotificationKind` lists the kinds: system, security, account and general.
Its documentation says where to add one. A notification may carry a
`NotificationTarget`; the app gives the notification center and `PushHost` a
`pathForTarget` callback that turns it into a screen path (null: it leads
nowhere).

## Push

Push is a port: `PushRepository`. The template registers
`UnavailablePushRepositoryImpl`, which offers no push. See [docs/push.md](docs/push.md)
for the steps to connect Firebase or another provider.
