# Contributing

[Documentation](docs/README.md)

Keep commands focused and tool directories thin. Add catalog entries in `lib/catalog.json` and domain behavior in `lib/domain.py`. Shared CLI and file handling live in `lib/core.py`. Run `make generate` after catalog or help changes.

Add fixture-based coverage for observable behavior and failure cases. Run `make check test-all` before opening a pull request. Report optional dependency skips. Never use a personal library as test data.

Explain what changed, why, and which tests ran in pull requests. Keep output verification, source retention, offline defaults, and filename handling intact.

## Reproducible development

Use the [development environments guide](docs/development-environments.md) for devenv, Docker, Podman, and Apple container.

## Devcontainer

See [the devcontainer guide](.devcontainer/README.md) for the repository toolchain,
setup, checks and platform limits.

## Secrets

The tools need no credentials, and CI is credential-free. If a change ever needs
a secret, store it in the `archiving-utils` Infisical project linked by
[`.infisical.yaml`](.infisical.yaml) and read it from the environment with
`infisical run --env=dev -- COMMAND`. Never commit secret values or put them in
`config.json`.
