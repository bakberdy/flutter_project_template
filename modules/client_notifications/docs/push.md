# Push

Push goes through `PushRepository` (`lib/src/common/domain/repositories/push_repository.dart`).
The module ships two implementations, and the build's services value
(`Env.services`, the `SERVICES` define) picks one:

| Build | Push repository | Push |
| --- | --- | --- |
| `SERVICES=gms` (iOS, Android with Google Play) | `FirebasePushRepositoryImpl` | Firebase Cloud Messaging |
| `SERVICES=no-gms` (Android without Google services) | `UnavailablePushRepositoryImpl` | none |

Both are registered in the dependency injection with the injectable
environment of their value (`@gmsServices`, `@noGmsServices` from `core`); the
app builds it with `sl.init(environment: Env.services.name)`. The notification
center works in either build.

`FirebasePushRepositoryImpl` works on iOS and Android only. Anywhere else, and while
the Firebase project is not configured, it answers as `UnavailablePushRepositoryImpl`
does: the permission cannot be read or asked (a silent
`PushUnavailableFailure`, so the app shows nothing about push), there is no
token and no push arrives.

## Connect Firebase

1. **Create the Firebase project** and add an iOS and an Android app with the
   bundle ids of `config/brand/brand.<flavor>.json`.
2. **Fill in the env file** (`config/env/client/config.<flavor>.json`) from the
   Firebase console (Project settings, Your apps):
   `FIREBASE_API_KEY`, `FIREBASE_PROJECT_ID`, `FIREBASE_MESSAGING_SENDER_ID`
   (the project number), `FIREBASE_ANDROID_APP_ID` and `FIREBASE_IOS_APP_ID`.
   Firebase starts from these values (`FirebasePushSetupDataSource`): no
   `google-services.json`, `GoogleService-Info.plist` or Google services Gradle
   plugin is needed. While a value the platform needs is empty, push stays
   unavailable. For store builds, set the matching `<FLAVOR>_FIREBASE_*`
   secrets (see `.github/docs/secrets.md`).
3. **iOS:** upload the APNs key of the app to the Firebase project (Project
   settings, Cloud Messaging). The app already has the Push Notifications
   entitlement (`aps-environment` in `Runner.entitlements`) and the
   `remote-notification` background mode (`Info.plist`); the App ID of the
   bundle id needs the Push Notifications capability in the Apple developer
   account.
4. **Android:** nothing more. `firebase_messaging` declares the notification
   permission of Android 13 and later; `requestPermission` asks for it.
5. **Implement `PushTokenDataSource`** against the backend and register it in
   the app (see `docs/connect-your-backend.md`). It receives the token, the
   platform, the interface language and the permission answer.
6. **Resolve targets.** Add the targets of your screens to
   `pathForNotificationTarget` of the module
   (`features/notifications_tab/presentation/navigation/`),
   which the notification center and `PushHost` call to get the path of each
   screen a push or a notification may open.
7. **Check it on devices:** first launch asks for the permission after the
   explanation, a denied answer shows the banner with a link to the system
   settings, a tap on a push opens its target, and sign-out removes the token.

## What the backend sends

The token is the FCM registration token. A push carries its values in the
data part, as text, and its title and text in the notification part:

| Data key | Meaning |
| --- | --- |
| `notification_id` | The id of the matching item in the notification center, so a tap marks it read |
| `kind` | The `NotificationKind` key (`system`, `security`, `account`, `general`); an unknown or missing key reads as `general` |
| `target_type`, `target_value` | Where a tap leads (`NotificationTarget`); none when `target_type` is missing or empty |

The system shows a push with a notification part while the app is in the
background. `firebaseBackgroundMessageHandler` only starts Firebase in its
background isolate; handle data-only messages there.

## Another provider

A store of devices without Google services has its own push SDK. Implement
`PushRepository` on it in `lib/src/common/data/repositories/`, as
`FirebasePushRepositoryImpl` does: map the platform answers to `PushPermission`,
return errors as failures and never let a stream error. Register it with the
`no-gms` environment in place of `UnavailablePushRepositoryImpl`, and keep its native
libraries out of the `gms` build the way `apps/client_app/android/app/build.gradle.kts`
keeps Google's out of the `nogms` build.
