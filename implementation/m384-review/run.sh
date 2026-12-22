#!/bin/bash
# E-780, E-781: tools-local/onnode.sh -c 16 -t 30:00 -m 48G -- bash wt/m384r-exp/implementation/m384-review/run.sh <julia tree> <label> [julia-debug's command]
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=$(cd "$H/../../../.." && pwd); source $R/env.sh > /dev/null 2>&1; ulimit -c 0
JT=$(cd "$1" && pwd); L=$2; J=${3:-$JT/usr/bin/julia}
export JULIA_PKG_PRECOMPILE_AUTO=0 JULIA_PKG_OFFLINE=true JULIA_LOAD_PATH="@:@stdlib:$H/pkgs"
one() { local none=$1 seed=$2; export M384R_NONE=$none M384R_SEED=$seed JULIA_DEPOT_PATH=$R/wt/m384r-depot/$L-$none-$seed:$R/.julia-depot:
  rm -rf $R/wt/m384r-depot/$L-$none-$seed
  echo "=== $L: $([ $none = 0 ] && echo stand-ins || echo 'no stand-in (control)'), seed $seed"
  for c in stress.jl "-t8 stress.jl threads" stale.jl; do echo "--- $c"; (cd $H; timeout -s KILL 100 $J --startup-file=no $c 2>&1 | cut -c1-220 | head -40; echo "exit ${PIPESTATUS[0]}"); done; }
{ echo "node $(hostname), $(date -Is), julia $(git -C $JT rev-parse --short=10 HEAD), $J"; } > $H/logs/run-$L.log
for a in "0 1" "0 2" "0 3" "1 1"; do one $a > $H/logs/.run-$L-${a/ /-} 2>&1 & done; wait
cat $H/logs/.run-$L-* >> $H/logs/run-$L.log; rm $H/logs/.run-$L-*
