#!/bin/bash
# The two cores' images written by a process that checked them, and by one that did not, with the library as users get it
# (engine off) and with the bounds engine compiled in (on, `prefs-on/`): the walk, the images' sizes, the load.
# tools-local/onnode.sh -c 4 -t 60:00 -m 24G -- bash wt/m384-exp/implementation/m384/cores.sh <label> <julia tree>
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=$(cd "$H/../../../.." && pwd); source $R/env.sh > /dev/null 2>&1; ulimit -c 0
L=$1; JT=$(cd "$2" && pwd); out=$H/logs/cores-$L.log; export JULIA_PKG_OFFLINE=true
{ echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), julia $(git -C $JT rev-parse --short=10 HEAD), TraitWorld $(git -C $R/TraitWorld rev-parse --short HEAD)"
  for eng in off on; do for c in ODECore:env:ODECore TraitTables:env-tables:TableCore; do for w in no yes; do
    IFS=: read -r C E M <<< $c; D=$R/wt/m384-depot-cores-$L-$eng; export JULIA_DEPOT_PATH=$D:$R/.julia-depot:
    [ $eng = on ] && export JULIA_LOAD_PATH="@:$H/prefs-on:@stdlib" || export JULIA_LOAD_PATH="@:@stdlib"
    J="$JT/usr/bin/julia --startup-file=no --project=$H/$E"
    echo "=== $M, engine $eng, its image written by a process that checked it: $w"; rm -rf $D/compiled/v1.13/$C
    [ $w = yes ] && export JULIA_TW_PACKAGE_CHECK=$M || unset JULIA_TW_PACKAGE_CHECK
    $J -e 'using TraitWorld; Base.compilecache(Base.identify_package(ARGS[1]))' $C 2>&1 | grep "package check\]\|bounds" | cut -c1-160 | head -2; unset JULIA_TW_PACKAGE_CHECK
    stat -c '%s bytes %n' $D/compiled/v1.13/$C/*.so 2>/dev/null | sed "s#$D/compiled/v1.13/##"
    $J $H/cores.jl $C $M 2>&1 | cut -c1-200 | grep -v "^      " | head -40
    [ $eng = off ] && { for i in 1 2 3 4 5 6 7; do $J -e 'using TraitWorld; const N = Symbol(ARGS[1]); print(round(1000*(@elapsed @eval using $N); digits = 1), " ")' $C; done; echo "ms: seven loads"; }
  done; done; done; } > $out 2>&1
