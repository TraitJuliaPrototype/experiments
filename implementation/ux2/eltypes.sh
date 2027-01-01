#!/bin/bash
# eltypes.jl on the build and on its base before tjoin (wt/opt-julia, a7867d742d, next with opt), same packages.   tools-local/onnode.sh -c 4 -m 32G -t 30:00 -- <this>
source "$(dirname "$0")/common.sh"; X=$U/eltypes; rm -rf $X; workdir $X
{ header; cd $X; $J --startup-file=no --project=. $H/eltypes.jl $H 2>&1 | grep -v '^ ' ; } > $L/eltypes.log
{ B=$R/wt/opt-julia; echo "base julia $($B/julia --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)')"; mkdir -p $U/depot-base; cd $X
  JULIA_DEPOT_PATH=$U/depot-base:$R/.julia-depot: $B/julia --startup-file=no --project=. $H/eltypes.jl $H 2>&1 | grep -v '^ '; } > $L/eltypes-base.log
cat $L/eltypes.log; echo ---; cat $L/eltypes-base.log
