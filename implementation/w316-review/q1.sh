#!/bin/bash
# w316-review (E-680): the const-result change on plain code, on one julia tree (no library): the system image's
# instances (prog/cidump.jl), typical constant-propagation cases (prog/constprop.jl), and Base's compiler test files that
# the oracle matrix does not run (Compiler/effects, Compiler/irpasses; Compiler/inference and Compiler/inline are in the
# matrix, E-674).
#     tools-local/onnode.sh -c 4 -m 24G -t 0:50:00 -- bash <this> <label> <julia tree> [part ...]
# Parts: cidump constprop tests (default all). Logs: logs/q1-<label>.log, logs/cidump-<label>.txt.gz, logs/q1-<label>-<test>.log.
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
label=$1; T=$R/$2; shift 2; J=$T/julia
export JULIA_DEPOT_PATH=$R/wt/w316r-depot/q1-$label:$R/.julia-depot: JULIA_PKG_OFFLINE=true
L=$H/logs/q1-$label.log; mkdir -p $H/logs
echo "# q1 $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia ${T#$R/} built $($J --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)' 2>/dev/null)" >> $L
for part in ${@:-cidump constprop tests}; do
  case $part in
    cidump)
      timeout 900 nice -n 10 $J --startup-file=no $H/prog/cidump.jl $H/logs/cidump-$label.txt >> $L 2>&1; echo "cidump: exit $?" >> $L
      gzip -f $H/logs/cidump-$label.txt ;;
    constprop)
      timeout 600 nice -n 10 $J --startup-file=no $H/prog/constprop.jl >> $L 2>&1; echo "constprop: exit $?" >> $L ;;
    tests)
      for t in Compiler/effects Compiler/irpasses; do
        f=$H/logs/q1-$label-$(echo $t | tr / _).log; s=$(date +%s)
        timeout 1500 nice -n 10 $J --startup-file=no -e "Base.runtests([\"$t\"]; ncores=1)" > $f 2>&1; rc=$?
        sum=$(grep -A3 -E '^Test Summary' $f | grep '|' | tail -1 | tr -s ' ')
        echo "tests: $t | exit $rc | $sum | $(grep -oE 'SUCCESS|FAILURE' $f | tail -1) | $(( $(date +%s) - s )) s" >> $L
      done ;;
  esac
done
echo "# end $(date -Is) load $(cut -d' ' -f1-3 /proc/loadavg)" >> $L
cat $L
