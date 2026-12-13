# Changelog

## Unreleased

- Move hosted validation to Woodpecker: add hadolint, build-only runtime and devcontainer image checks, a Windows checkout-integrity pipeline and a gated macOS one. Remove the duplicated GitHub CI and Source lint workflows. Docker now only publishes; Pages deploys on `site/` changes; the development-environment workflow is a manual fallback.
- Reject symlinks hidden by parent-path normalization before reading inputs or publishing outputs.
- Reject symlinked configuration and manifest paths. Use regular files for these inputs; dangling default-config links now report an error.

- Add repeatable `--exclude` globs for batch source selection, tree comparisons, and manifest verification. Folder packing rejects exclusions.

- Add `library-summary` to the CLI and read-only MCP server for file counts, total bytes, empty files, size ranges, and extension totals without reading media contents.

- Verify saved `hash-manifest` responses directly, while retaining support for bare entry arrays. Reject malformed manifests and ambiguous relative paths.
- Skip hashing files with unique byte sizes during duplicate detection.
- Bound queued batch operations to twice the worker count while preserving report order.

## 0.1.0

Initial command suites with source retention, verified output publication, batch processing, JSON reports, read-only MCP, fixture tests, and a searchable GitHub Pages command index with an Archify architecture diagram.
