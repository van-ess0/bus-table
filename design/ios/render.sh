#!/bin/sh
# Renders the iOS app icon PNGs from the SVGs here. Needs rsvg-convert and ImageMagick.
set -eu
cd "$(dirname "$0")"
out=../../app/ios/Assets.xcassets/AppIcon.appiconset
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
for name in default dark tinted; do
    rsvg-convert -w 1024 -h 1024 "icon-$name.svg" -o "$tmp/$name.png"
done
strip='png:exclude-chunks=date,time'
# The default icon must not have an alpha channel.
magick "$tmp/default.png" -alpha off -define "$strip" "PNG24:$out/AppIcon.png"
magick "$tmp/dark.png" -define "$strip" "PNG32:$out/AppIcon-Dark.png"
# Gray with alpha. The SVG is already neutral, so take one channel unchanged.
magick "$tmp/tinted.png" -define "$strip" -define png:color-type=4 -define png:bit-depth=8 "$out/AppIcon-Tinted.png"
