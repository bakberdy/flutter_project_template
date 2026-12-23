# Tag-driven releases

The client app is released by a tag.

## Tag contract

```text
client-<environment>-v<MAJOR.MINOR.PATCH>
```

Supported tags:

- `client-development-v1.2.3`
- `client-production-v1.2.3`

Every tag must point to the current default-branch HEAD. Its version must match
the `apps/client_app/pubspec.yaml` version before `+`. There are no manual
deployment triggers and release workflows never commit version changes back to
the repository.

## Workflows

| Workflow | Does |
| --- | --- |
| `pull-request-validation.yml` | The merge gate: repository checks, security checks and the dummy-brand build. Deploys nothing. |
| `client-gradle-cache.yml` | Fills the Gradle cache for the Android builds of the merge gate. Runs on `main` and every third day. |
| `update-goldens.yml` | Generates golden images on Linux when a pull request gets the label `update-goldens`. |
| `widgetbook-pages.yml` | Builds the Widgetbook catalogue for the web and deploys it to GitHub Pages. Manual start only. |
| `client-release.yml` | Validates the tag and starts both deliveries. |
| `client-android-deploy.yml` | Builds the Android bundle and uploads it to Google Play. Called by the release workflow only. |
| `client-ios-deploy.yml` | Builds the iOS archive and uploads it to TestFlight. Called by the release workflow only. |

Development and production are isolated with these GitHub environments:

- `client-development`
- `client-production`

Production reviewer approvals are configured on the `client-production`
environment.

## Gradle cache of the merge gate

Maven Central refuses a runner whose address downloaded too much (429, Too Many
Requests). The two Android builds of the merge gate therefore restore the
downloads of an earlier build with `.github/actions/restore-gradle-cache`.

- A pull request restores only what its own runs or a run on `main` saved, so
  `client-gradle-cache.yml` fills the cache on `main`. It builds only when `main`
  has no cache for its current `.fvmrc`, `pubspec.lock` and Gradle files.
- A pull request that changes one of these files starts from the last cache of
  `main` and still downloads what is new.
- Anyone can read the cache of a public repository through a pull request. Only
  a job without secrets saves it, and the store delivery never restores it.
- GitHub deletes a cache that nobody restored for 7 days, and switches off the
  schedule of a public repository after 60 days without activity. Turn it on
  again under Actions, or start the workflow by hand.

## Setup for a repository created from this template

1. Create the `client-development` and `client-production` GitHub
   environments.
2. Add the signing, store and build secrets of [`secrets.md`](secrets.md) to
   the matching environments.
3. Follow [`android.md`](android.md) and [`ios.md`](ios.md) for the keystores,
   certificates and store apps.
4. Set the application version in `apps/client_app/pubspec.yaml`, merge it
   through the protected default branch, then create and push the tag.

Example:

```bash
git tag client-production-v1.2.3
git push origin client-production-v1.2.3
```
