#!/bin/bash
# w198-review: the review's session probes (prog/portcheck.jl, eqmixed.jl, declcache.jl) on the fix (julia w197
# d5d6167518 as built, TraitWorld w198 47e4f2b), and gates n125, n126 as committed on next fe608c8e02 (TraitWorld
# unified 929d206) and on the fix. Logs: logs/<what>-<label>.log
#     tools-local/onnode.sh -c 4 -m 24G -t 1:00:00 -- bash <this> probes|gates <label> <julia tree> <library tree>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
what=$1; label=$2; T=$R/$3; LIB=$R/$4; J=$T/julia
export JULIA_DEPOT_PATH=$R/wt/w198-review-depot/$label:$R/.julia-depot: JULIA_PKG_OFFLINE=true
L=$H/logs/$what-$label.log
echo "# $what $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia ${T#$R/} built $($J --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)') library ${LIB#$R/} $(git -C $LIB log -1 --format=%h)" > $L
if [ $what = probes ]; then
  for p in eqmixed declcache; do
    nice -n 10 timeout 900 $J --startup-file=no --project=$LIB $H/prog/$p.jl 2>&1 | cut -c1-400 >> $L; echo "$p: exit ${PIPESTATUS[0]}" >> $L
  done
  nice -n 10 timeout 1500 $J --startup-file=no --project=$H/env_fix -e 'Base.Precompilation.precompilepkgs(["TraitCSV", "TraitTables", "TraitDifferentialEquations"])' > $H/logs/portcheck-$label-precompile.log 2>&1
  echo "precompile: exit $?" >> $L
  nice -n 10 timeout 1200 $J --startup-file=no --project=$H/env_fix $H/prog/portcheck.jl 2>&1 | grep -E "^portcheck|rror" | cut -c1-500 >> $L; echo "portcheck: exit ${PIPESTATUS[0]}" >> $L
else
  for g in n125_base_members_checked n126_build_base_members; do
    s=$(date +%s); out=$(nice -n 10 timeout -s KILL 1200 $J --startup-file=no --project=$LIB $H/../gates/$g.jl 2>&1); rc=$?
    [ $rc = 0 ] && echo "PASS $g ($(( $(date +%s) - s )) s)" >> $L || echo "FAIL $g (exit $rc, $(( $(date +%s) - s )) s)" >> $L
    echo "$out" | grep -vE '^\s+\[[0-9]+\]|^\s+@ |^basemember: ' | tail -25 | sed 's/^/    /' | cut -c1-400 >> $L
  done
fi
echo "# end $(date -Is)" >> $L
cat $L
