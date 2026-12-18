#!/bin/bash
# FT-A3 (a): the corpus, the library's files and the given gates on the stage's trees (wt/fta3a-julia, wt/fta3a-tw), each
# with the stage's depot in front of the workspace's. With SHADOW=1 the record's shadow log is on
# (JULIA_RECORD_SHADOW=logs/shadow-<label>.log).
#     tools-local/onnode.sh -c 8 -t 1:30:00 -- bash <this> <label> [corpus] [lib] [gate patterns…] ['*' for every gate]
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
label=$1; shift; ulimit -c 0
source "$R/env.sh" > /dev/null 2>&1
L=$H/logs/check-$label.log
JT=${JT:-wt/fta3a-julia}; J=$R/$JT/julia; LIB=$R/${LIB:-wt/fta3a-tw}
export JULIA_DEPOT_PATH=$R/${DEPOT:-wt/fta3a-depot}:$R/.julia-depot:
if [ "${SHADOW:-0}" = 1 ]; then export JULIA_RECORD_SHADOW=$H/logs/shadow-$label.log; : > $JULIA_RECORD_SHADOW; fi
echo "# check $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $JT $(git -C $R/$JT log -1 --format=%h)$(git -C $R/$JT diff --quiet || echo +dirty) TraitWorld $(git -C $LIB log -1 --format=%h)$(git -C $LIB diff --quiet || echo +dirty) experiments $(git -C $R/experiments log -1 --format=%h) shadow ${SHADOW:-0}" > $L
for a in "$@"; do
  case $a in
    corpus) echo "## corpus" >> $L; nice -n 10 $J --startup-file=no --project=$LIB $R/experiments/implementation/must-refuse/run.jl -v >> $L 2>&1 ;;
    lib) echo "## libeach" >> $L; nice -n 10 $J --startup-file=no --project=$LIB $R/experiments/implementation/ft3/libtests.jl $LIB >> $L 2>&1 ;;
    all) echo "## gates (all)" >> $L; TW_ROOT=$R LIB=$LIB bash $R/experiments/implementation/gates/run_all.sh $R/$JT >> $L 2>&1 ;;
    *) echo "## gates $a" >> $L; TW_ROOT=$R LIB=$LIB bash $R/experiments/implementation/gates/run_all.sh $R/$JT "$a" >> $L 2>&1 ;;
  esac
done
grep -E "^(rows:|FAIL|files:|gates:|stage gates:)" $L
