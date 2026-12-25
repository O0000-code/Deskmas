#!/bin/sh
# Tests of the snow. They need no screen: a bank on its own, and a whole desk that is not there. All parts run at the same time.
cd "$(dirname "$0")/.."; T=$(mktemp -d); S=Sources/Deskmas; P="shore sky life snowfall depths hurried things dock edges closing dragged wild displays returns seams"
cp tests/bank.swift $T/main.swift; sed -n '/^struct Stand /,/^}/p' $S/Village.swift > $T/stand.swift; cp tests/world.swift $T/
( swiftc -O -swift-version 5 $T/main.swift $S/Tools.swift $S/Bank.swift $S/Slides.swift $T/stand.swift -o $T/bank 2>&1 | grep error:; [ -x $T/bank ] && $T/bank > $T/0.txt || touch $T/bad ) &
( swiftc -O -wmo -num-threads 8 -swift-version 5 -parse-as-library $(ls $S/*.swift | grep -v /main.swift) tests/dock.swift tests/edges.swift $T/world.swift -o $T/world 2>&1 | grep error: ) &
wait; [ -x $T/bank ] && [ -x $T/world ] || { rm -rf $T; exit 1; }
for p in $P; do ( $T/world --part $p --store app.deskmas.tests.$$.$p --lang zh > $T/$p.txt 2>&1 || { echo "FAIL $p stopped" >> $T/$p.txt; touch $T/bad; } ) & done
wait; cat $T/*.txt; [ ! -e $T/bad ]; R=$?; for p in $P; do defaults delete app.deskmas.tests.$$.$p >/dev/null 2>&1; done; rm -rf $T; exit $R
