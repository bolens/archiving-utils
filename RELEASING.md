# archiving-utils delivery playbook

[Documentation](docs/README.md)

This repository delivers reviewed source and its generated site from `main`.
`VERSION` is the CLI version authority. There is no versioned artifact release
workflow. Do not invent release tags or package publication for documentation or CI maintenance.

## Prepare and validate

Branch from current `origin/main` in a clean worktree. Preserve unrelated work.
Run `make check test-all` using disposable fixtures; report dependency skips.
For catalog/help changes run `make generate` and verify the generated output.
Workflow changes also require `actionlint` and
`zizmor --offline --min-severity medium --min-confidence medium .github`.
Review the full diff and new history for secrets and personal paths.

## Push, merge, and verify

Create a focused Conventional Commit, then run
`git push --set-upstream origin HEAD` and open a PR against `main`.
Require `ci/woodpecker/pr/woodpecker` (both Python lanes included) and every applicable current-head check, review
the complete diff, resolve conversations, and squash-merge. Administrators
follow the same protections. Zero approving reviews support solo maintenance;
force pushes and default-branch deletion are disabled.

Verify the Woodpecker pipeline on the merged SHA and the Pages deployment when `site/` changed.
Delete only the verified merged feature branch. Never bypass protection or
use a personal media library as a publication smoke test.

## Recover and future releases

Repair or revert through a new reviewed PR. Preserve source media and existing
outputs during recovery. Before the first versioned release, define the artifact contract, verification,
and rollback procedure, and tie `VERSION` and the tag to an immutable source SHA.

Fleet policy: <https://github.com/bolens/.github/blob/main/RELEASING.md>.

## Source lint

Woodpecker's `source-and-workflow-policy` step checks maintained Python, JavaScript and CSS selected by
[`.github/source-lint.json`](.github/source-lint.json). The duplicate hosted
Source lint workflow and its required context are removed. Keep `ci/woodpecker/pr/woodpecker` and every retained current-head
check required; the [CI index](docs/woodpecker-transition.md) maps local commands
and native ownership.

Use the [shared local reproduction instructions](https://github.com/bolens/.github/blob/7603518f305fb76f7bb1b9979f2692521f633b82/docs/source-lint.md)
with the pinned tooling revision. Review exclusions when adding source files;
generated and imported files retain their native validation. Retained platform,
artifact, deployment and release checks keep their existing authority.

## Container delivery

Woodpecker lints both Dockerfiles with hadolint and builds the runtime and
devcontainer images without pushing on relevant PRs. The hosted Docker workflow
only publishes: on main pushes and manual dispatch it runs
`make test-docker` on the exact image, then publishes it to GHCR with `latest`
and full-commit tags. Verify the Publish GHCR job and pull and smoke-test the
published digest after merge. Roll back by digest as described in
[Docker](docs/docker.md). Container delivery does not bump VERSION or create a
source release tag. PRs never publish packages.

## Woodpecker validation

The locked Linux native `devenv test`, explicit Python 3.11/3.14 compatibility
lanes, pinned source/workflow policy, hadolint and build-only image checks run on
Woodpecker. See the [CI contract](docs/woodpecker-transition.md) for required
backends, log evidence and remaining hosted workflows. Require the native
current-head result. GitHub keeps only GHCR publication, Pages deployment and a
manually dispatched development-environment fallback (macOS `devenv test` and
actual Docker development/devcontainer runs) until mac01 has Nix. Verify the
genuine merged-main native pipeline before declaring delivery complete. Recover
through a corrective or revert PR.

Woodpecker image references require monthly manual review and review after
security releases; existing dependency automation does not discover them.
Updates need an immutable reference and actual native execution. No product
version, tag, or release is created by this automation maintenance.
