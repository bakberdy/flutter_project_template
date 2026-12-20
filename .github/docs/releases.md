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
| `update-goldens.yml` | Generates golden images on Linux when a pull request gets the label `update-goldens`. |
| `widgetbook-pages.yml` | Builds the Widgetbook catalogue for the web (the runner is generated in CI, never committed) and deploys it to GitHub Pages. Manual start only. |
| `client-release.yml` | Validates the tag and starts both deliveries. |
| `client-android-deploy.yml` | Builds the Android bundle and uploads it to Google Play. Called by the release workflow only. |
| `client-ios-deploy.yml` | Builds the iOS archive and uploads it to TestFlight. Called by the release workflow only. |

Development and production are isolated with these GitHub environments:

- `client-development`
- `client-production`

Production reviewer approvals are configured on the `client-production`
environment.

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
