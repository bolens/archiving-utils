# Woodpecker compatibility checks

[Documentation](README.md)

The existing Woodpecker workflow retains its locked Linux `devenv test` and adds
explicit Python 3.11 and 3.15 compatibility steps. Each pinned Debian Trixie image
asserts its interpreter version before running `make PYTHON=python3 check test-all`.
Test subprocesses resolve the same image interpreter. Fixtures receive private
HOME/XDG/TMPDIR paths; no host library or Docker socket is mounted.

`bash scripts/ci/check-python.sh 3.11` (or `3.15`) is the lane entrypoint. It
requires the real domain backend before invoking tests, so a missing core tool
cannot silently turn the functional suite into a skip. Existing optional format
or codec skips remain visible in unittest output. Native job logs retain the
combined check/test output and the producer exit code; the helper removes its
private temporary report and environment on success or failure.

Both compatibility lanes install `libarchive-tools` and ShellCheck 0.12.0 through `scripts/ci/install-shellcheck.sh` (checksum-verified release binary, matching local hooks), run `bsdtar --version` and require the actual libarchive shared library before the full comic/archive tests.

`bash scripts/ci/check-policy.sh` runs the same pinned shared maintained-source
policy as the removed hosted Source lint workflow, followed by actionlint 1.7.12 and
zizmor 1.33.1 with offline medium-severity/medium-confidence thresholds. It
fetches immutable tooling revision `cbe2f2d4e393819c9041853aee2b055807fec90d`, uses
Ruff 0.17.7, ShellCheck 0.12.0 and its locked Node dependencies, and removes invocation-owned
tooling, caches and the Python environment. Checks are credential-free.

## Repository CI groups

Use the [shared CI vocabulary](https://github.com/bolens/.github/blob/main/docs/woodpecker-transition.md#ci-organization):
`validate`, `test`, `site` and `publish` identify purpose, with descriptive
subgroups. These labels preserve existing workflow and protected-status names.

The current workflow identity remains `woodpecker`; required statuses keep that
identity until a separately reviewed migration. Use these canonical entrypoints
for local reproduction and Woodpecker execution:

| Phase / group | Woodpecker step | Local entrypoint |
| --- | --- | --- |
| `validate` / development | `development-environment` | `devenv test` |
| `validate` / source and workflow policy | `source-and-workflow-policy` | `bash scripts/ci/check-policy.sh` |
| `test` / Python 3.11 | `test-python-3-11` | `bash scripts/ci/check-python.sh 3.11` |
| `test` / Python 3.15 | `test-python-3-15` | `bash scripts/ci/check-python.sh 3.15` |
| `validate` / containers | `container-lint` | `hadolint --failure-threshold warning Dockerfile` (and `.devcontainer/Dockerfile`) |
| `validate` / runtime image | `runtime-image` (kaniko build, no push) | `make test-docker` |
| `validate` / devcontainer image | `devcontainer-image` (kaniko build, no push) | `docker build .devcontainer` |
| `validate` / Windows checkout | `windows.yml` `checkout-integrity` (win01) | `git status --porcelain=v1 --untracked-files=no`; `git ls-files --eol` |
| `validate` / macOS checkout | `macos.yml` `checkout-integrity` (mac01, gated) | same as Windows |
| `site` / generated site | Python lanes (`make check`); hosted Pages deploys on main | `make check` verifies the committed generated site |
| `publish` / runtime container | hosted Docker/GHCR (main, dispatch) | `make test-docker`; publication stays on trusted main |

The Python helper delegates to the existing `make check test-all` command rather
than copying tests. Local compatibility reproduction requires the selected
interpreter first on PATH and the same real backend packages as the lane image.
The policy helper uses public downloads into a private temporary directory; it
does not install tools into the developer's environment.

## Workflow files

`.woodpecker/woodpecker.yml` keeps the protected identity
`ci/woodpecker/pr/woodpecker`. The image build steps run only when Docker-relevant
paths or `.woodpecker/**` change, and on manual runs. Both use unprivileged kaniko
with `dry-run`, so they prove the images build but never run them.

`.woodpecker/windows.yml` runs on win01 (local backend, Git and PowerShell only)
for main pushes, PRs and manual runs. The product targets GNU/Linux; this step only
proves an NTFS checkout reproduces the commit with LF working files.
`.woodpecker/macos.yml` performs the same check on mac01 in POSIX sh. mac01 is still
being provisioned, so it runs only on the `os-checks` cron or a manual run with
`UTILS_OS_CHECKS=1` (or `macos`).

## Delivery boundary

Require actual native PR and genuine-main success for `ci/woodpecker/pr/woodpecker`.
The hosted CI, Source lint and PR Docker workflows are removed; their tests,
source/workflow policy and Dockerfile lint run in Woodpecker. Hosted GitHub
workflows remain only where they need GitHub itself:

- `docker.yml` publishes to GHCR with the repository token on main pushes and
  manual dispatch, after `make test-docker` on the exact image.
- `pages.yml` deploys `site/` on main pushes that change it, and on dispatch.
- `devenv.yml` is a manual (`workflow_dispatch`) fallback for macOS `devenv test`
  and the actual Docker development image and devcontainer runs. Woodpecker has no
  Docker daemon to run a freshly built image, and mac01 has no Nix yet. Dispatch it
  for changes to `devenv.*` or `.devcontainer/**` until mac01 gets Nix.
- Spec Kit, auto-assign and Dependabot automation are forge-only.
- `pr-labeler.yml` labels same-repository pull requests by changed area from
  `.github/labeler.yml`.

Pull requests no longer run `make test-docker` or upload test-report artifacts;
step logs hold the unittest report. This change creates no release tag or product
version. Recover through a corrective or revert PR without changing media.
