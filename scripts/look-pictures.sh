#!/bin/sh
# Makes Resources/look-*.jpg, the pictures on the Appearance page: one snowfall, drawn in every way, close enough to tell them apart. And welcome.jpg, the same from further away. Needs the wallpapers in build/media.
cd "$(dirname "$0")/.." && tests/film.sh >/dev/null && mkdir -p build/looks && rm -f build/looks/*.png || exit 1
W=build/media/wallpapers/frozenfirs.heic
build/film/film card --look all --out build/looks --at 4.2 --before 12 --wall $W --scale 5 --crop 113,137,142,75 --clean --store cards >/dev/null &
mkdir -p build/looks/far; build/film/film card --look fresh --out build/looks/far --at 4.2 --before 12 --wall $W --scale 3 --crop 112,88,270,142 --clean --store far >/dev/null & wait
for l in $(ls build/looks | sed -n "s/^card-\(.*\)-.*\.png$/\1/p"); do sips -s format jpeg -s formatOptions 82 build/looks/card-$l-*.png --out Resources/look-$l.jpg >/dev/null & done
sips -s format jpeg -s formatOptions 82 build/looks/far/*.png --out Resources/welcome.jpg >/dev/null & wait; ls Resources/look-*.jpg Resources/welcome.jpg | wc -l
