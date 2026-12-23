# Session Navigation Guidelines

These instructions are mandatory for tasks involving logout, account deletion,
or navigation caused by user/session state changes.

## Logout

Treat logout as an explicit user action. Whenever the user can see and activate
a localized logout label, add `NavigationEvent.loggedOut()` to the `NavigationBloc`
(`context.read<NavigationBloc>()`). `SessionScope` forgets the pending
intent first, then logs out; it is not a session end and shows no prompt.

Once the person is signed out, `SessionScope` closes every page above the shell,
as after an ended session, also one opened while the logout ran: a guest or the
next person must not land on their screens. A screen that starts a logout closes
nothing itself. Only `/sign-in` or the deletion notice stays if it opened in the
meantime: it is for the guest.

Never use the logout command for account deletion or any other non-logout
operation.

A logout always ends with a guest, also at the next start. The tokens and the
saved user are each a `SecureValue` (`core`): one that the device refuses to
delete counts as absent from then on. Its key, never its content, is noted in
the `LocalStorage`, and every start as a guest tries to delete it again. A new
sign-in replaces it.

## The navigation Bloc

`NavigationBloc` (in `shared`) passes navigation and session commands that start
outside a widget's own route to the app; its handlers call no use case.
`SessionScope` creates it once and provides it above the app. Its state also
holds the main tab a session start or a resumed action asks for
(`NavigationEvent.tabRequested(tab)`); the shell selects it when it appears and
adds `NavigationEvent.tabTaken()`, so a request made before the shell exists is
kept. It also holds the path of a link or a tapped push that arrives before the
user is settled, and opens it once.

## Other Account-State Changes

After another non-logout operation changes the current user's state, add
`NavigationEvent.userRefreshRequested()` to the `NavigationBloc`. A page that
adds it whenever the app is resumed does so only while it is the current route:
below the prompt of an ended session, or below the sign-in after it, a reload
finds a guest and the shell leaves the person's tab.

Changing the password in the browser is not a sign-in: it replaces the tokens
of the same account, so it never adds
`NavigationEvent.authenticated()` and the session phase stays as it is. Code
that saves or clears the stored tokens runs in the session `Lock` that `core`
registers, as the renewal does.

After account deletion, add `NavigationEvent.accountDeletionRequested(dueOn)` instead. It
reaches the session as an event (see "Account deletion" below), which clears
the tokens and shows the deletion-pending state; never log out for it.

## Opening sign-in and the deletion notice

Two paths are ordinary routes of the root router, always above the root
stack. Open them by path, like every cross-module page (see "Navigation" in
[`AGENTS.md`](../../AGENTS.md)), never with a flag:

| Path | Constant | Opens for |
|---|---|---|
| `/sign-in` | `ClientAuthPaths.signIn` | a guest, or a person whose session ended and whose stale user is still shown |
| `/deletion-notice?dueOn=` | `ClientProfilePaths.deletionNotice` | a guest only |

There is no registration path: `/sign-in` opens Keycloak's page in the
browser, where the person signs in or creates an account
(`ClientAuthPaths.signInWith(mode: 'register')` puts "Create account" first).

`ClientAppRouteGuard` refuses every other case and a flow that is already open.
It reads the user and the session phase from `UserBloc` and `SessionBloc`
through its closures. It decides one event-loop turn after a push, when every
earlier push is on the root stack. Opening one of the two removes the other
first.

- No flag may open a flow. The guard, the session and the screens hold
  no "open sign-in" state; a guest action writes the pending intent and then
  pushes `/sign-in`.
- Decide whether a flow is open from the root stack (`AuthFlowRoutes`),
  after the frame, never from the future of `pushPath`: it does not complete
  when the route is removed while covered or swapped by a guard.
- The root stack follows the user state only (`clientRoutesForUserState`) and
  never contains a flow. The suspended, banned and deleted account screens
  are driven by user state, not by paths.

## The session phase

Session logic is split three ways: the decision lives in use cases, the state
in `SessionBloc`, the execution in the `SessionListener` widget. The state is
a phase (what is true), never a command (what to do). The feature is
`client_profile/lib/src/features/session/`.

`SessionBloc` holds the current `SessionPhase` in its state (created once by
`SessionScope`, provided above the app, never a singleton); the route guard's
`sessionEnded` closure reads it there. Each event of the Bloc is one use case
that gets the phase and primitives (the user id, the load status), decides the
next phase and returns it; the use cases never call each other. The Bloc
handles its events one after another.

| Phase | Means | The listener |
|---|---|---|
| `active` | Nothing is going on | nothing |
| `starting` | A sign-in: the user loads | reloads the user; once a user loaded it closes the flow, waits for the route to leave and resumes the intent; a failed load closes the flow and the pages above the shell (the failure page with Retry shows, the intent stays stored) |
| `expiredPrompt(staleUserId)` | The session expired | shows the "Sign in" dialog and reports the answer |
| `revokedNotice(staleUserId)` | The session was revoked | shows the "You were signed out" popup and reports it closed |
| `reSigningIn(staleUserId)` | "Sign in" was chosen | opens `/sign-in` by path and reports when its push ended |
| `closing(staleUserId)` | Signed in again: the user loads | reloads the user; then closes the flow onto the same screen, and for another account (or a guest) also closes the pages and, for another account, forgets the previous intent |
| `endedSettling(staleUserId)` | Guest mode: the stale user is still shown | reloads the user and closes the pages above the shell |
| `deletionNoticePending(dueOn)` | The account is pending deletion | closes the flows and reloads the user; once a guest is loaded it opens `/deletion-notice` by path, once (a guest that does not settle within 15 seconds gets none) |

Events: session ended, prompt answered, notice acknowledged, flow seen, flow
closed, sign-in push ended, signed in, user changed (and the answer to the
reload the phase asked for), account state reported, deletion requested.

## After `NavigationEvent.authenticated()`

`SessionScope` adds `signedIn`; the phase decides.

- After an expired session (`reSigningIn`) the phase becomes `closing`: the
  user is reloaded, the flow is removed and nothing resumes. Another account
  also closes the pages above the shell and forgets the previous intent.
- Otherwise the phase becomes `starting`; a second `authenticated` while it or
  `closing` runs is ignored.

## When the session ends

A session end is not a logout and dispatches no logout event. `SessionScope`
reports each end of the API layer with the shown user id and whether a screen
can show a prompt; a guest, a gone screen, a session that is still starting,
a session that has already ended or a pending deletion notice show nothing. It
also says whether the app already knows the guest, who then loads nothing.

- Expired: a "Sign in" dialog; "Sign in" opens `/sign-in` by path. Watching
  the root stack is part of `SessionScope` (router mechanics stay in the app):
  after every frame while the phase is `reSigningIn`, the flow is closed when
  `/sign-in` is not on the stack after it was seen or its push
  ended; `SessionScope` then reports `flowClosed`. Closed without a
  sign-in means guest mode (`endedSettling`), which ends once the user in
  `UserBloc` is a guest or another user.
- Revoked: a popup, then guest mode.
- Account restriction: `UserBloc` keeps the restriction and the user reloads, so
  the root resolver switches to the restricted state. No token is cleared.

## Account deletion

`DeleteAccountScreen` adds `NavigationEvent.accountDeletionRequested(dueOn)`
to the `NavigationBloc`. `SessionScope` removes the deletion route and adds
`deletionRequested(dueOn)`; the use case clears the tokens through
`SessionRepository` and the phase becomes `deletionNoticePending`. A pending
deletion that the API layer reports (the refresh ended the session) enters the
same phase. The notice never opens while a user is signed in: the route guard
refuses it then.

## What the app passes to `SessionListener`

The listener sits right above the root navigator (`AppOverlays`). Beside the
navigator key it takes the callbacks for what only the app can do:
`openPath` (push a path on the root stack), `closeFlows` (remove `/sign-in`), `flowLeft` (wait for the
removed route to leave), `closePages`, `resumeIntent` and `selectTab`. It
reloads the user through `UserBloc`.

## The saved user at a cold start

`UserRepository` (`shared` `current_user`) saves the user on the device
(`SecureStorage`, one JSON value) after every successful load while a session is
stored, and empties it at a log-out, when a load answers that there is no
session and when an account deletion is requested. `main` reads it once before
the app starts and passes it to `UserBloc` as its first state, so the first
route is decided with it: a person who was signed in sees the shell at once,
not the splash, while the load runs. Until the load ends the user may be out of
date (a changed name, an account restricted meanwhile); the answer corrects it
and the root stack follows. A failed load keeps the saved user and its error;
it does not send the person back to the splash.

## Data a module keeps for the user

A module that keeps personal data on the device exports a use case that deletes
it. `SessionScope` calls it when the user becomes a known guest (a log-out, an
ended session), when another user takes over and when an account deletion is
requested. The examples are `ForgetNotificationsUseCase` of
`client_notifications`, and `ForgetDataExportUseCase` and
`ForgetProfilePhotosUseCase` of `client_profile`. The scope starts them side by
side and waits for none, so one that fails stops neither the others nor the
log-out.

A picture that may show a person is loaded with `resolveMediaImage` of `shared`:
it stays in memory and is never written to a file.
