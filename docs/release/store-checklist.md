# Store Checklist

## Checklist

## Release build records

No Production release has run yet. Each job of `production-release.yml` writes its
record to the run summary; link the run here ([how to run it](../ci.md#production-release)).

### Symbol-step dry run (FR-011, T039)

Pending. On 2026-11-30 it could not run: the workflow is not on `main` yet, and the
repository has no `production` environment, no Production secrets and no
`BUILD_OFFSET` variable.

| Date | Run URL | Failed at the symbol step | Reached a store |
|---|---|---|---|
