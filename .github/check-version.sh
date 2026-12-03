#!/usr/bin/env sh
# Fail unless typst.toml, the README import and the changelog all name the same version.
set -eu
cd "$(dirname "$0")/.."
version=$(sed -n 's/^version = "\(.*\)"/\1/p' typst.toml)
name=$(sed -n 's/^name = "\(.*\)"/\1/p' typst.toml)
status=0
grep -qF "@preview/$name:$version" README.md || {
    echo "README.md does not import @preview/$name:$version" >&2
    status=1
}
grep -qE "^## \[?$version\]?( |$)" CHANGELOG.md || {
    echo "CHANGELOG.md has no '## $version' heading" >&2
    status=1
}
exit $status
