#!/bin/bash
# FT-S2: the corpus, the library's files and the given gates on the stage's trees (wt/fts2-julia, wt/fts2-tw).
#     tools-local/onnode.sh -c 8 -t 1:00:00 -- bash <this> <label> [corpus] [lib] [gate patterns…]
R=$(cd "$(dirname "$0")/../../.." && pwd); label=$1; shift; ulimit -c 0
source "$R/env.sh" > /dev/null 2>&1
H=$R/experiments/implementation/fts2; L=$H/logs/check-$label.log; mkdir -p $H/logs
J=$R/wt/fts2-julia/julia; LIB=$R/wt/fts2-tw
export JULIA_DEPOT_PATH=$R/wt/fts2-depot:$R/.julia-depot:
echo "# check $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $(git -C $R/wt/fts2-julia log -1 --format=%h) TraitWorld $(git -C $LIB log -1 --format=%h)$(git -C $LIB diff --quiet || echo +dirty) experiments $(git -C $R/experiments log -1 --format=%h)" > $L
for a in "$@"; do
  case $a in
    corpus) echo "## corpus" >> $L; nice -n 10 $J --startup-file=no --project=$LIB $R/experiments/implementation/must-refuse/run.jl -v >> $L 2>&1 ;;
    lib) echo "## libeach" >> $L; nice -n 10 $J --startup-file=no --project=$LIB $R/experiments/implementation/ft3/libtests.jl $LIB >> $L 2>&1 ;;
    *) echo "## gates $a" >> $L; TW_ROOT=$R LIB=$LIB bash $R/experiments/implementation/gates/run_all.sh $R/wt/fts2-julia "$a" >> $L 2>&1 ;;
  esac
done
grep -E "^(rows:|PASS n|PASS f|FAIL|files:|gates:|stage gates:)" $L
