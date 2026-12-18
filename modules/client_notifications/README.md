# client_notifications

The notification center, the notification settings and the push port.

The package follows `docs/architecture/feature-module-structure.md`.
Localization and generated module assets are available internally through
`context.l10n` and `context.assets`. Internal context, assets, constants and
navigation paths must not be exported from the package barrel.

## Data sources

The features talk to Dart interfaces in `data/datasources/`. The template
registers an in-memory `Sample...` implementation of each, marked with
`SampleDataSource`, so the app runs without a server (and refuses a production
start while one is registered). An app replaces a sample with an
implementation of its own in the dependency injection. Each interface
documents what a real implementation must do, return and throw.

| Interface | Sample | Purpose |
| --- | --- | --- |
| `NotificationDataSource` | `SampleNotificationDataSource` | list with paging, read one, read all, unread count |
| `NotificationSettingsDataSource` | `SampleNotificationSettingsDataSource` | which kinds of notification are on |
| `PushTokenDataSource` | `SamplePushTokenDataSource` | registers the push token of this device |

Every sample has `calls` (a `SampleCalls` of `core`) to add a delay, hold a
call or fail the next one, which is how tests and the screens are exercised.

## Kinds and targets

`NotificationKind` lists the kinds: system, security, account and general.
Its documentation says where to add one. A notification may carry a
`NotificationTarget`; the app registers its own `NotificationTargetResolver` to
turn it into a screen path.

## Push

Push is a port: `PushGateway`. The template registers
`UnavailablePushGateway`, which offers no push. See [docs/push.md](docs/push.md)
for the steps to connect Firebase or another provider.
