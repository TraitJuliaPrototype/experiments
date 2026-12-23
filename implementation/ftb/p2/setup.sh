#!/bin/bash
# setup.sh : the packages and programs of sizes 1, 4, 16 in wt/ftb-p2, an environment with them, each checked with the bounds engine on
#     LIB, JT, SIZES; tools-local/onnode.sh -c 8 -m 40G -- bash <this>
set -eu; R=$PWD; H=$(cd "$(dirname "$0")" && pwd); D=$R/wt/ftb-p2; JT=$R/${JT:-wt/ftb-julia2}; LIB=$R/${LIB:-wt/ftb-tw}; S=${SIZES:-1 4 16}
mkdir -p $D/env; python3 $H/gen.py $D $S; export JULIA_PKG_OFFLINE=true JULIA_DEPOT_PATH=$R/wt/ftb-depot-p2:$R/.julia-depot: JULIA_LOAD_PATH="@:$R/experiments/implementation/ne10/prefs-on:@stdlib"
$JT/julia --startup-file=no --project=$D/env -e "using Pkg; Pkg.develop([PackageSpec(path=p) for p in ARGS])" $LIB $(for s in $S; do echo $D/FTP$s $D/PTP$s; done) 2>&1 | tail -3
for s in $S; do echo "== size $s"; $JT/julia -t1 --startup-file=no --project=$D/env $H/check.jl $D/prog$s.jl > $D/check$s.log 2>&1 || true; grep -v '^ *\[\|^ *@' $D/check$s.log | tail -${TAIL:-12}
  $JT/julia -t1 --startup-file=no --project=$D/env $D/plain$s.jl > $D/plain$s.log 2>&1 || true; tail -2 $D/plain$s.log; done
