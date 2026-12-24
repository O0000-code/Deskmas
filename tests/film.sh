#!/bin/sh
# Builds the film maker into build/film. Then:  build/film/film push --out push.mp4 --look fresh --store film
set -e
cd "$(dirname "$0")/.."; mkdir -p build/film
sh scripts/metal.sh build/film/default.metallib; cp Resources/flakes.png build/film/; ln -sfn ../../Resources/trim build/film/trim
swiftc -O -wmo -parse-as-library $(ls Sources/Deskmas/*.swift | grep -v /main.swift) tests/film.swift -o build/film/film
