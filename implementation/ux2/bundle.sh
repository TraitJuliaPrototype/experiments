#!/bin/bash
# the session as written (sessions/written.jl) with `bundle = true` in its line of the binary; the bundle alone (../bin/alone.sh).
# Then: a script file that holds the whole session and builds, without a bundle.        tools-local/onnode.sh -c 4 -m 32G -t 30:00 -- <this>
source "$(dirname "$0")/common.sh"; X=$U/bundle; rm -rf $X
{ header
workdir $X/p; sed -e 's/^make_executable(main, "decay")$/make_executable(main, "decay"; bundle = true)/' -e 's|`./decay |`./decay/bin/decay |' $H/sessions/written.jl > $X/written.jl
session $X/p $X/written.jl s; cat $X/p/s.tsv; grep -a -E '^\[ Info|^ERROR|^Process|^decay|^  ' $X/p/s.log | grep -a -E 'Info: decay|ERROR|bundle' | cut -c1-400
cd $X/p; du -sh --apparent-size decay; du -sh decay; find decay -type f | wc -l
for a in visit2.csv wrong.csv wrongtype.csv none.csv; do for v in "" "--setenv HOME /tmp"; do echo "--- alone [$v]: decay $a"; FONTS=1 EXTRA="$v" $I/bin/alone.sh $X/p/decay $X/p /app/bin/decay $a > o 2> e; c=$?; cat o; grep -v -i 'fontconfig\|cache' e | grep . ; echo "exit $c, $(wc -l < e) lines on stderr, $(grep -c 'Fontconfig error' e) Fontconfig errors"; done; done
echo "== a script file that holds the session up to the build"
workdir $X/f; { awk '/^#-- 7 the binary/{exit} {print}' $H/sessions/written.jl; echo 'make_executable(main, "decay")'; } > $X/f/script.jl
(cd $X/f; $J --startup-file=no --project=. script.jl > script.log 2>&1; echo "exit $?"); grep -a -E '^\[ Info|^ERROR|could not|undefined symbol|expression starting' $X/f/script.log | cut -c1-300; wc -l $X/f/script.log
header
} > $L/bundle.log 2>&1; cat $L/bundle.log
