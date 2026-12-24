#!/bin/sh
# Releases flow: ./release.sh 0.0.4
#
# Sets the version, checks, commits and pushes to main. CI does the rest: when the
# builds pass, it tags the commit and publishes the binaries.
set -eu
cd "$(dirname "$0")"

die() {
    echo "release: $*" >&2
    exit 1
}

version=${1:-}
echo "$version" | grep -Eqx '[0-9]+\.[0-9]+\.[0-9]+' || die "usage: ./release.sh 0.0.4"
command -v blood >/dev/null || PATH="$HOME/.blood/bin:$PATH"
command -v blood >/dev/null || die "blood is needed"

[ "$(git branch --show-current)" = main ] || die "not on main"
[ -z "$(git status --porcelain)" ] || die "commit or stash your changes first"
git fetch --quiet origin main
git merge-base --is-ancestor origin/main HEAD || die "main is behind origin; pull first"
found=0
git ls-remote --exit-code --tags origin "refs/tags/v$version" >/dev/null || found=$?
case $found in
    0) die "v$version is already released" ;;
    2) ;;
    *) die "cannot read the tags on origin" ;;
esac

# The tree was clean, so this only undoes what is changed below.
trap 'git checkout --quiet HEAD -- package.blood cli.blood' EXIT
trap 'exit 1' HUP INT TERM

set_version() {
    sed "s/$2\"[^\"]*\"/$2\"$version\"/" "$1" >"$tmp" && cat "$tmp" >"$1"
    grep -qF "$2\"$version\"" "$1" || die "no version in $1"
}
tmp=$(mktemp)
set_version package.blood 'version: '
set_version cli.blood 'const VERSION: str = '
rm -f "$tmp"

blood check
blood test
if ! git diff --quiet; then git commit --quiet -m "$version" package.blood cli.blood; fi
git push origin main
echo "v$version is released when CI passes: https://github.com/NavidJalali/flow/actions"
