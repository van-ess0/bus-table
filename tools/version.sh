#!/bin/sh
# Prints the version a build carries. "Version:" in the Sailfish spec is the
# release being worked on. A clean checkout of the tag v<version> builds exactly
# that; any other checkout adds the commit, e.g. 0.1+1a2b3c4, and ".dirty" if
# there are uncommitted changes. With --ordered the commit time comes first
# (0.1+202612050130.1a2b3c4), so that package managers see newer builds as
# upgrades. BUILD_COMMIT names the commit instead of HEAD (CI, pull requests).
set -eu
repo=$(cd "$(dirname "$0")/.." && pwd)
base=$(sed -n 's/^Version: *//p' "$repo/rpm/harbour-bustable.spec")

# CI building a tag: it has to be the release written in the sources.
if [ "${GITHUB_REF_TYPE:-}" = tag ]; then
    if [ "$GITHUB_REF_NAME" != "v$base" ]; then
        echo "version.sh: tag $GITHUB_REF_NAME does not match version $base" >&2
        exit 1
    fi
    echo "$base"
    exit 0
fi
# Without git (a source archive) the sources say it: CI writes the commit of the
# copy it builds into the spec's "Release:", which is 1 otherwise.
if [ ! -e "$repo/.git" ] || ! command -v git >/dev/null 2>&1; then
    release=$(sed -n 's/^Release: *//p' "$repo/rpm/harbour-bustable.spec")
    if [ "$release" = 1 ]; then
        echo "$base"
    else
        echo "$base+$release"
    fi
    exit 0
fi

changes=$(git -C "$repo" status --porcelain)
if [ -z "$changes" ] && git -C "$repo" tag --points-at HEAD | grep -qxF "v$base"; then
    echo "$base"
    exit 0
fi
commit=${BUILD_COMMIT:-$(git -C "$repo" rev-parse HEAD)}
suffix=$(printf %.7s "$commit")
if [ "${1:-}" = --ordered ]; then
    time=$(TZ=UTC git -C "$repo" log -1 --format=%cd --date=format-local:%Y%m%d%H%M)
    suffix=$time.$suffix
fi
if [ -n "$changes" ]; then
    suffix=$suffix.dirty
fi
echo "$base+$suffix"
