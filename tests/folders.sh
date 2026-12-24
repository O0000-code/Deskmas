#!/bin/bash
# Safety of the folder icons, on throw-away folders only: re-dress, foreign icons, renamed folders, reused paths, disconnected disk
cd "$(dirname "$0")/.."; X="$PWD/${1:-dist}/Deskmas.app/Contents/MacOS/Deskmas"; [ -x "$X" ] || { echo "FAIL there is no $X: build it first"; exit 1; }; BAD=0; B=b; b(){ "$X" "$@" --store xmas.own --lang en; }; T=$(mktemp -d); D=$T/Own; mkdir "$D"; echo a > "$D/a.txt"; mkdir "$D/sub"; echo b > "$D/sub/b.txt"; R=$'Icon\r'; I="$D/$R"
swiftc -O tests/othericon.swift -o $T/other 2>/dev/null; seticon(){ $T/other set "$1"; }; unicon(){ $T/other remove "$1"; }
ck(){ if eval "$2"; then echo "PASS $1"; else echo "FAIL $1"; BAD=1; fi; }
fp(){ md5 -q "$1/$R/..namedfork/rsrc"; }
[ -e "$I" ] && unicon "$D"; $B --undress >/dev/null 2>&1; m=$(find "$D" -type f ! -name "$R" -exec md5 -q {} + | md5)
$B --dress "$D"; ck "dressed" '[ -e "$I" ]'
$B --dress "$D"; ck "dressed again" '[ $? = 0 ]'
$B --dress "$D" --set native; ck "another paper" '[ $? = 0 ]'
$B --undress "$D"; ck "restored" '[ ! -e "$I" ]'
seticon "$D" >/dev/null; h=$(fp "$D")
$B --dress "$D" 2>/dev/null; ck "refuses a folder with its own icon" '[ $? = 1 ]'
$B --undress "$D"; ck "leaves a foreign icon alone" '[ "$(fp "$D")" = "$h" ]'
unicon "$D"; $B --dress "$D"; t=$(stat -f %m "$I"); seticon "$D" >/dev/null; touch -t $(date -r $t +%Y%m%d%H%M.%S) "$I"; h=$(fp "$D")
$B --undress "$D"; ck "foreign icon with the same time stamp is kept" '[ "$(fp "$D")" = "$h" ]'
unicon "$D"
$B --dress "$D"; mv "$D" "$D-moved"; $B --undress; ck "renamed folder is found and restored" '[ ! -e "$D-moved/$R" ]'
$B --dress "$D-moved"; mv "$D-moved" "$D"; mkdir "$D-moved"; seticon "$D-moved" >/dev/null; h=$(fp "$D-moved")
$B --undress; ck "another folder at the old path is left alone" '[ "$(fp "$D-moved")" = "$h" ] && [ ! -e "$I" ]'
unicon "$D-moved"; rmdir "$D-moved"
$B --dress /nonexistent 2>/dev/null; ck "missing folder refused" '[ $? = 1 ]'
xattr -w 'com.apple.icon.folder#S' '{"sym":"heart"}' "$D"; $B --dress "$D" 2>/dev/null; ck "Finder's own folder symbol refused" '[ $? = 1 ] && [ ! -e "$I" ]'; xattr -d 'com.apple.icon.folder#S' "$D"
V=$T/vol; rm -f $V.dmg; hdiutil create -size 12m -fs APFS -volname PSTest $V.dmg >/dev/null; hdiutil attach -nobrowse -mountpoint $V $V.dmg >/dev/null; mkdir $V/Presents
$B --dress $V/Presents; ck "dressed on a disk image" '[ -e "$V/Presents/$R" ]'; hdiutil detach $V >/dev/null
$B --undress 2>/dev/null; ck "disconnected disk is reported and remembered" '[ $? = 1 ]'
hdiutil attach -nobrowse -readonly -mountpoint $V $V.dmg >/dev/null; $B --undress 2>/dev/null; ck "read-only disk is reported" '[ $? = 1 ]'; hdiutil detach $V >/dev/null
hdiutil attach -nobrowse -mountpoint $V $V.dmg >/dev/null; $B --undress; ck "restored when it comes back" '[ $? = 0 ] && [ ! -e "$V/Presents/$R" ]'; hdiutil detach $V >/dev/null
$B --dress "$D"; cp -Rp "$D" "$D-moved"; mv "$D" "$D-away"; mv "$D-moved" "$D"; h=$(fp "$D"); $B --undress; ck "a copy at the old place is left alone, the original restored" '[ "$(fp "$D")" = "$h" ] && [ ! -e "$D-away/$R" ]'
unicon "$D"; /bin/ls -A "$D" | wc -l | tr -d ' '; mv "$D" $T/copy; mv "$D-away" "$D"
( cd "$D" && $B --dress "" 2>/dev/null ); ck "empty name refused" '[ ! -e "$I" ]'
E=$T/Gone; mkdir "$E"; $B --dress "$E"; unicon "$E" >/dev/null; rmdir "$E"; $B --undress; ck "deleted folder is forgotten" '[ $? = 0 ]'
$B --undress "$E" 2>/dev/null; ck "unknown folder is reported" '[ $? = 1 ]'
ln -s "$D" "$D-link"; $B --dress "$D-link"; ck "a link dresses the real folder" '[ -e "$I" ]'; $B --undress "$D-link"; ck "and restores it" '[ ! -e "$I" ]'; rm "$D-link"
mkdir "$T/--odd"; echo c > "$T/keep"; $B --dress "$D"; ( cd $T && $B --undress --odd 2>/dev/null ); ck "a name that looks like an option undoes nothing" '[ $? = 1 ] && [ -e "$I" ]'; $B --undress "$D"
mkdir $T/m; for i in 1 2 3 4 5 6 7 8; do mkdir $T/m/$i; done; for i in 1 2 3 4 5 6 7 8; do $B --dress $T/m/$i --role music & done; wait; $B --undress; ck "eight copies at once: every folder is remembered" '[ -z "$(find $T/m -name "$R")" ]'
"$X" --store xmas.own --undress -- 2>/dev/null; ck "an empty list of folders is not all folders" '[ $? = 1 ]'
"$X" --lang en --undress --store 2>/dev/null; ck "an option without its value stops" '[ $? = 1 ]'
$B --dress "$D"; defaults export xmas.own - | python3 -c "
import sys,plistlib,json; p=plistlib.loads(sys.stdin.buffer.read()); b=json.loads(p['folders']); b[-1]['was']=b[-1].pop('print'); p['folders']=json.dumps(b).encode(); sys.stdout.buffer.write(plistlib.dumps(p))" > $T/cut.plist; defaults import xmas.own $T/cut.plist
$B --undress "$D"; ck "broken off while changing to another icon: still restored" '[ $? = 0 ] && [ ! -e "$I" ]'
ck "contents unchanged" '[ "$(find "$D" -type f ! -name "$R" -exec md5 -q {} + | md5)" = "$m" ]'
defaults delete xmas.own 2>/dev/null; rm -rf "$HOME/Library/Application Support/Deskmas/xmas.own" "$T"; exit $BAD
