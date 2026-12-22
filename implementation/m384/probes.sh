#!/bin/bash
# The small packages' probes: tools-local/onnode.sh -c 4 -t 40:00 -m 24G -- bash wt/m384-exp/implementation/m384/probes.sh <julia tree> <label>
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=$(cd "$H/../../../.." && pwd); source $R/env.sh > /dev/null 2>&1
JT=$(cd "$1" && pwd); L=$2; out=$H/logs/probes-$L.log; ulimit -c 0
D=$R/wt/m384-depot-probes-$L; rm -rf $D; mkdir -p $D
export JULIA_DEPOT_PATH=$D:$R/.julia-depot: JULIA_PKG_PRECOMPILE_AUTO=0 JULIA_PKG_OFFLINE=true
plain="@:@stdlib:$H/pkgs"
{ echo "node $(hostname), $(date -Is), julia $(git -C $JT rev-parse --short=10 HEAD)$(git -C $JT diff --quiet || echo +dirty), TraitWorld $(git -C $R/TraitWorld rev-parse --short HEAD)"
  run() { echo "--- $*"; (cd $H; $R/experiments/tools/oracles/lim.sh ${TL:-300} 12 -- ${JX:-$JT/usr/bin/julia} --startup-file=no "$@" 2>&1 | cut -c1-240 | head -70; echo "exit ${PIPESTATUS[0]}"); }
  for none in 0 1; do export PM384_NONE=$none; rm -rf $D/compiled; export JULIA_LOAD_PATH=$plain
    echo "=== the packages' type is $([ $none = 0 ] && echo a stand-in || echo 'no stand-in (control)')"
    run table.jl; run stale.jl no; run stale.jl; run second.jl; run crash.jl; TL=90 run nohash.jl
  done
  echo "=== the library as users get it"; export JULIA_LOAD_PATH="@:@stdlib:$H/pkgs"
  TL=900 run --project=$R/TraitWorld library.jl; TL=240 run --project=$R/TraitWorld library2.jl; } > $out 2>&1
