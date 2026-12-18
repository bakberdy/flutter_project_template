# Connecting push

The template ships no push provider. `UnavailablePushGateway` is registered as
the `PushGateway`: the permission cannot be asked, there is no token, nothing
is registered with the backend and no push arrives. The notification center
works without it. Connect a provider in these steps.

1. **Add the provider to the app**, not to this module. For Firebase Cloud
   Messaging: add `firebase_core` and `firebase_messaging` to the app,
   put the platform configuration files in place
   (`GoogleService-Info.plist` for iOS, `google-services.json` for Android),
   enable the Push Notifications capability and the background modes for iOS,
   and add the notification permission for Android 13 and later.
   Another provider is connected the same way: its plugin and its platform
   setup belong to the app. The iOS setup uses Swift Package Manager only.
2. **Initialize the provider** before the dependency injection is built, in the
   app's start-up code.
3. **Implement `PushGateway`** (`domain/gateways/push_gateway.dart`) on top of
   the provider:
   - `permission` and `requestPermission` map the platform answer to
     `PushPermission` and never open a dialog except in `requestPermission`;
   - `token` returns the registration token, or null when none can be made;
     `tokenRefreshes` emits each rotated token; `deleteToken` drops it;
   - `foregroundMessages`, `openedMessages` and `initialMessage` map a received
     message to `PushMessage` (kind, title, text, optional id of the center
     item and an optional `NotificationTarget`);
   - errors are returned as failures, never thrown, and the streams never
     error.
   Register it in the dependency injection in place of
   `UnavailablePushGateway` (a `@LazySingleton(as: PushGateway)` in the app,
   with the unavailable one excluded from the environment).
4. **Handle background messages** in the app with the provider's own
   top-level handler. The center is the record of notifications: a push should
   carry the id of its item so a tap marks it read.
5. **Implement `PushTokenDataSource`** against the backend and register it in
   place of `SamplePushTokenDataSource`. It receives the token, the platform,
   the interface language and the permission answer.
6. **Resolve targets.** Register a `NotificationTargetResolver` that returns
   the path of each screen a push or a notification may open.
7. **Check it on devices:** first launch asks for the permission after the
   explanation, a denied answer shows the banner with a link to the system
   settings, a tap on a push opens its target, and sign-out removes the token.
