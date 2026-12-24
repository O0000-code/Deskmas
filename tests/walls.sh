#!/bin/sh
# Putting the old wallpaper back: the real code against a pretend desktop. The real wallpaper is not touched.
cd "$(dirname "$0")/.."; T=$(mktemp -d); S=Sources/Deskmas
{ echo "import AppKit"; sed -n '/^enum Walls {/,/^}/p' $S/Library.swift | sed 's/NSWorkspace\.shared/Pretend.shared/g; s/private static var movingNow: Bool {/private static var movingNow: Bool { return pretendMoving }; private static var reallyMoving: Bool {/'; } > $T/Real.swift
swiftc -swift-version 5 -parse-as-library $T/Real.swift $S/Tools.swift tests/walls.swift -o $T/walls 2> $T/log || { cat $T/log; exit 1; }
$T/walls --store xmas.walls --lang en; r=$?; rm -rf "$T"; exit $r
