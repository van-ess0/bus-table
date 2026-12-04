#!/bin/sh
# Downloads Qt archives and unpacks them. Used by CI.
# Usage: tools/fetch-qt.sh <manifest> <destination>
# A manifest line is "<sha1> <url>". Needs curl, shasum and 7z.
set -eu
MANIFEST=$1
DEST=$2
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$DEST"
grep -v '^#' "$MANIFEST" | while read -r sum url; do
    file=$TMP/${url##*/}
    # download.qt.io redirects to mirrors; the checksum is what is trusted.
    curl --proto '=https' --proto-redir '=https' -fsSL --retry 3 -o "$file" "$url"
    printf '%s  %s\n' "$sum" "$file" | shasum -a 1 -c -
    7z x -y -o"$DEST" "$file" >/dev/null
    rm "$file"
done
# The ICU archive may hold bare libraries, which belong in lib/.
for library in "$DEST"/libicu*; do
    [ -e "$library" ] || [ -L "$library" ] || continue
    mkdir -p "$DEST/lib"
    mv "$library" "$DEST/lib/"
done
