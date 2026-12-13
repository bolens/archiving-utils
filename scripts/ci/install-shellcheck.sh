#!/usr/bin/env bash
# Install the pinned ShellCheck release so local, hook and CI results agree.
set -euo pipefail
if [[ $# != 1 ]]; then
  printf 'usage: install-shellcheck.sh DESTINATION_DIRECTORY\n' >&2
  exit 2
fi
destination=$1
version=v0.12.0
sha256=11b3672390576d2dc9d7172d52d51a90f917100b07e0f840a1a96bcc6bc9294e
scratch=$(mktemp -d "${TMPDIR:-/tmp}/utility-shellcheck.XXXXXX")
trap 'rm -rf -- "$scratch"' EXIT
curl --fail --silent --show-error --location --retry 3 \
  --output "$scratch/shellcheck.tar.gz" \
  "https://github.com/koalaman/shellcheck/releases/download/$version/shellcheck-$version.linux.x86_64.tar.gz"
printf '%s  %s\n' "$sha256" "$scratch/shellcheck.tar.gz" | sha256sum --check --strict
tar -xzf "$scratch/shellcheck.tar.gz" -C "$scratch" "shellcheck-$version/shellcheck"
mkdir -p -- "$destination"
install -m 0755 -- "$scratch/shellcheck-$version/shellcheck" "$destination/shellcheck"
"$destination/shellcheck" --version
