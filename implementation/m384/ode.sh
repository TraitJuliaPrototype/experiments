#!/bin/bash
# ODECore's image written by a process that checked it, and by one that did not: the walk, the images' sizes, the load.
# tools-local/onnode.sh -c 4 -t 40:00 -m 24G -- bash wt/m384-exp/implementation/m384/ode.sh <label> <julia tree>
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=$(cd "$H/../../../.." && pwd); source $R/env.sh > /dev/null 2>&1; ulimit -c 0
L=$1; JT=$(cd "$2" && pwd); out=$H/logs/ode-$L.log; D=$R/wt/m384-depot-ode-$L; export JULIA_DEPOT_PATH=$D:$R/.julia-depot: JULIA_PKG_OFFLINE=true
J="$JT/usr/bin/julia --startup-file=no --project=$H/env"
{ echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), julia $(git -C $JT rev-parse --short=10 HEAD), TraitWorld $(git -C $R/TraitWorld rev-parse --short HEAD)"
  for w in no yes; do echo "=== ODECore's image written by a process that checked it: $w"; rm -rf $D/compiled/v1.13/ODECore
    [ $w = yes ] && export JULIA_TW_PACKAGE_CHECK=ODECore || unset JULIA_TW_PACKAGE_CHECK
    $J -e 'using TraitWorld; Base.compilecache(Base.identify_package("ODECore"))' > /dev/null 2>&1; unset JULIA_TW_PACKAGE_CHECK
    for d in TraitWorld ODECore; do stat -c '%s %n' $D/compiled/v1.13/$d/* 2>/dev/null | sed "s#$D/compiled/v1.13/##; s#_[A-Za-z0-9]*\.#.#"; done
    $J $H/ode.jl 2>&1 | cut -c1-220 | head -60
    for i in 1 2 3 4 5 6 7; do $J -e 'using TraitWorld; print(round(1000*(@elapsed @eval using ODECore); digits = 1), " ")'; done; echo "ms: seven loads"
  done; } > $out 2>&1
