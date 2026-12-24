#!/bin/sh
# The decorations, on a desk that is not there: tests/decor.sh shots DIR [--dusk yes] [--snow 2] [--all], cards DIR and things DIR for the pictures of the settings page, or check [PART]
cd "$(dirname "$0")/.."; O=build/trim; mkdir -p $O; cp Resources/flakes.png $O/; ln -sfn ../../Resources/trim $O/trim; rm -f $O/log
all() { bad=0; for p in $P; do wait $p || bad=1; done; P=""; [ $bad = 0 ]; }
P=""; [ $O/default.metallib -nt Resources/looks/trim.metal ] && [ -z "$(find Resources -name "*.metal" -newer $O/default.metallib)" ] || { sh scripts/metal.sh $O/default.metallib & P=$!; }
[ -z "$(find Sources tests/decor.swift -newer $O/trim-test 2>/dev/null)" ] && [ -x $O/trim-test ] || swiftc -O -wmo -num-threads 8 -swift-version 5 -parse-as-library $(ls Sources/Deskmas/*.swift | grep -v /main.swift) tests/decor.swift -o $O/trim-test > $O/log 2>&1 || { grep -A4 -E "error|ld:|duplicate|Undefined" $O/log | head -30; exit 1; }
all || { echo "the shaders do not compile"; rm -f $O/default.metallib; exit 1; }
case "$1" in shots|cards|things) mkdir -p "$2"; for s in plates,torn bit,straw wool,cut print,wood home,ice; do $O/trim-test "$@" --only $s --store testtrim & P="$P $!"; done;; *) for s in ${2:-lists desk grip plates torn bit straw wool cut print wood home ice}; do $O/trim-test check --part $s --store testtrim$s & P="$P $!"; done;; esac
all
