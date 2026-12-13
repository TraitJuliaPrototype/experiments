#!/bin/bash
# FT-A1: the corpus, the library's files and the given gates on the stage's trees (wt/fta1-julia, wt/fta1-tw), under one
# move-1 mode (MOVE1: unset the build's default, 0 the present walk, 7 the shadow log); the corpus and the library run
# through after.jl (cachecheck and move 1's counters at the end, the shadow log's lines kept).
#     tools-local/onnode.sh -c 8 -t 1:30:00 -- bash <this> <label> [corpus] [lib] [gate patterns…]
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); label=$1; shift; ulimit -c 0
source "$R/env.sh" > /dev/null 2>&1
L=$H/logs/check-$label.log
JT=${JT:-wt/fta1-julia}; J=$R/$JT/julia; LIB=$R/${LIB:-wt/fta1-tw}
export JULIA_DEPOT_PATH=$R/${DEPOT:-wt/fta1-depot}:$R/.julia-depot:
[ -n "$MOVE1" ] && export JULIA_MEMBERSHIP_MOVE1=$MOVE1
export JULIA_MEMBERSHIP_SHADOW_LOG=1
echo "# check $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $JT $(git -C $R/$JT log -1 --format=%h)$(git -C $R/$JT diff --quiet || echo +dirty) TraitWorld $(git -C $LIB log -1 --format=%h)$(git -C $LIB diff --quiet || echo +dirty) experiments $(git -C $R/experiments log -1 --format=%h) MOVE1=${MOVE1:-default}" > $L
for a in "$@"; do
  case $a in
    corpus) echo "## corpus" >> $L; nice -n 10 $J --startup-file=no --project=$LIB $H/after.jl $R/experiments/implementation/must-refuse/run.jl -v >> $L 2>&1 ;;
    lib) echo "## libeach" >> $L; nice -n 10 $J --startup-file=no --project=$LIB $H/after.jl $R/experiments/implementation/ft3/libtests.jl $LIB >> $L 2>&1 ;;
    *) echo "## gates $a" >> $L; TW_ROOT=$R LIB=$LIB bash $R/experiments/implementation/gates/run_all.sh $R/$JT "$a" >> $L 2>&1 ;;
  esac
done
grep -E "^(rows:|PASS n|PASS f|FAIL|files:|gates:|stage gates:|cachecheck:|move1 )" $L
echo "shadow lines: $(grep -c '^shadow disagreement' $L)"
