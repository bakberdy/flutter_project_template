# Session Navigation Guidelines

These instructions are mandatory for tasks involving logout, account deletion,
or navigation caused by user/session state changes.

## Logout

Treat logout as an explicit user action. Whenever the user can see and activate
a localized logout label, call `loggedOut()` on the `NavigationController`
(`context.read<NavigationController>()`).

Never use the logout command for account deletion or any other non-logout
operation.

## Other Account-State Changes

After account deletion or another non-logout operation changes the current
user's state, call `refreshUser()` on the `NavigationController`.

## Opening sign-in, registration and the deletion notice

Three paths are ordinary routes of the root router, always above the root
stack. Open them by path, like every cross-module page (see "Navigation" in
[`AGENTS.md`](../../AGENTS.md)), never with a flag:

| Path | Constant | Opens for |
|---|---|---|
| `/sign-in` | `ClientAuthPaths.signIn` | a guest, or a person whose session ended and whose stale user is still shown |
| `/sign-up` | `ClientAuthPaths.signUp` | the same |
| `/deletion-notice?dueOn=` | `ClientProfilePaths.deletionNotice` | a guest only |

`ClientAppRouteGuard` refuses every other case, a later step opened by path
(`/sign-in/code`, `/sign-up/profile`) and a flow that is already open or
being pushed. Opening one of the three removes the other two first.

- No flag may open a flow. The guard, the coordinators and the screens hold
  no "open sign-in" state; a guest action writes the pending intent and then
  pushes `/sign-in`.
- Decide whether a flow is open from the root stack (`AuthFlowRoutes`),
  after the frame, never from the future of `pushPath`: it does not complete
  when the route is removed while covered or swapped by a guard.
- The root stack follows the user state only (`clientRoutesForUserState`) and
  never contains a flow. The suspended, banned and deleted account screens
  are driven by user state, not by paths.

## After `NavigationController.authenticated()`

`SessionStartCoordinator` runs one sequence; a second `authenticated` while
it runs is ignored.

- After an expired session, `SessionEndCoordinator.completeReSignIn()` ends
  the re-sign-in: the user is refreshed, the flow is removed, and nothing
  resumes. Another account also closes the pages above the shell and
  forgets the previous intent.
- Otherwise the user is refreshed and the sequence waits until it settles.
  With a loaded user the flow is removed, a registration asks the shell for
  the Home tab, the sequence waits for the route to leave the navigator, then
  the `PendingIntentListener` (`shared`) resumes the stored intent; the app
  gives it the known action types, the label and the run of an action and the
  two tab callbacks.
- When the load fails, the flow is removed and the pages above the shell
  close; the failure page with Retry shows and the intent stays stored.

## When the session ends

`SessionEndCoordinator` is not a logout and dispatches no logout event.

- Expired: a "Sign in" dialog; "Sign in" opens `/sign-in` by path. The flow is
  closed when, after a frame, neither `/sign-in` nor `/sign-up` is on the
  root stack; closed without a sign-in means guest mode.
- Revoked: a popup, then guest mode.
- Deletion pending: `AccountStateCoordinator` closes the flows and refreshes
  the user; once it has settled as a guest it pushes `/deletion-notice`.
