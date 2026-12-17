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

## Pipelines

- `.github/workflows/client-release.yml` handles Client Android and iOS.
- `.github/workflows/pull-request-validation.yml` is the repository merge gate
  and does not deploy.

Development and production are isolated with these GitHub environments:

- `client-development`
- `client-production`

Production reviewer approvals are configured on the `client-production`
environment.

## Setup for a repository created from this template

1. Create the `client-development` and `client-production` GitHub
   environments.
2. Add the signing and store secrets from `android.md` and `ios.md` to the
   matching environments.
3. Set the application version in `apps/client_app/pubspec.yaml`, merge it
   through the protected default branch, then create and push the tag.

Example:

```bash
git tag client-production-v1.2.3
git push origin client-production-v1.2.3
```
