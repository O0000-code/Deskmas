#!/bin/sh
# Compiles the shaders, the shared part and every look, into one library: scripts/metal.sh OUT.metallib
set -e
cd "$(dirname "$0")/.."; T=$(mktemp -d)
cat Resources/Shaders.metal Resources/looks/*.metal > $T/all.metal
xcrun metal -std=metal3.1 -c $T/all.metal -o $T/all.air 2> $T/log || { grep error $T/log; rm -rf $T; exit 1; }
xcrun metallib $T/all.air -o "$1"; rm -rf $T
