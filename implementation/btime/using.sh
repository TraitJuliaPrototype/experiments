#!/bin/bash
# using.sh [label]: the `using` line of the session, five processes; by package; the instances compiled; sampled with C frames.
#   tools-local/onnode.sh -c 4 -m 16G -t 20:00 -- <this>
source "$(dirname "$0")/common.sh"; N=${1:-using}; X=$U/$N; workdir $X; cd $X
P="TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations, Statistics"
{ header
$J --startup-file=no --project=. -e "using $P" # (the files into the page cache)
echo "== start, using (@time), the whole process; five times"
for i in 1 2 3 4 5; do t=$(now); $J --startup-file=no --project=. -e 't=time_ns(); @eval using '"$P"'; u=time_ns(); print("using ", round((u-t)/1e9; digits=3), " s")'; echo ", process $(el $t) s"; done
for i in 1 2 3; do t=$(now); $J --startup-file=no --project=. -e '1'; echo "an empty process $(el $t) s"; done
echo "== by package"; $J --startup-file=no --project=. -e "using InteractiveUtils; @time_imports using $P"
echo "== compiled"; $J --startup-file=no --project=. --trace-compile=u.trace --trace-compile-timing -e "using $P"; cat u.trace
echo "== sampled"
perf --buildid-dir $U/buildid record -F 2999 -g -o u.perf $J --startup-file=no --project=. -e "using $P" > u.rec 2>&1
perf --buildid-dir $U/buildid script -i u.perf -F comm,tid,time,ip,sym,dso 2> /dev/null > u.script; ls -la u.script
python3 -I $H/uphases.py < u.script
header; } > $L/$N.log 2>&1; cat $L/$N.log
