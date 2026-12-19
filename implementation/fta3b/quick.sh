#!/bin/bash
# FT-A3 (b): the quick checks after a build (a few minutes): the stage's gates n108, n109, n110; E-599's order probe;
# the probe of the check's records for verify_main. On a compute node: tools-local/onnode.sh -c 4 -- bash <this> <label>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
label=$1; J=$R/${JT:-wt/fta3b-julia}/julia; LIB=$R/${LIB:-wt/fta3b-tw}
export JULIA_DEPOT_PATH=$R/${DEPOT:-wt/fta3b-depot}:$R/.julia-depot:
echo "# quick $label $(date -Is) $(hostname) | julia $(git -C $R/${JT:-wt/fta3b-julia} log -1 --format=%h) TraitWorld $(git -C $LIB log -1 --format=%h)$(git -C $LIB diff --quiet || echo +dirty)"
for g in n108_call_record n109_settled_below; do
  out=$(nice -n 10 $J --startup-file=no --project=$R/experiments/implementation $H/../gates/$g.jl 2>&1 < /dev/null); rc=$?
  [ $rc = 0 ] && echo "PASS $g" || { echo "FAIL $g (exit $rc)"; echo "$out" | tail -12 | sed 's/^/    /'; }
done
out=$(nice -n 10 $J --startup-file=no --project=$LIB $H/../gates/n110_session_sites.jl 2>&1 < /dev/null); rc=$?
[ $rc = 0 ] && echo "PASS n110_session_sites" || { echo "FAIL n110_session_sites (exit $rc)"; echo "$out" | tail -12 | sed 's/^/    /'; }
nice -n 10 $J --startup-file=no $H/s3order.jl > $H/logs/s3order-$label.log 2>&1; echo "s3order exit $?"
nice -n 10 $J --startup-file=no --project=$LIB $H/vmprobe.jl > $H/logs/vmprobe-$label.log 2>&1; echo "vmprobe exit $?"
