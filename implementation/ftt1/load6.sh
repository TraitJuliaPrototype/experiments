#!/bin/bash
# GT-42 after the activation's cut (julia 676dcf4169 on): load.sh twice (heads and stage, 4 fresh processes each), then the
# walk's totals at `using TraitWorld` on the stage (JULIA_MEMBERSHIP_LOG; declares, replays, ..., the memberships not
# walked), and ODECore's cold report on the stage (gt39.jl) for the review's §8.
#     tools-local/onnode.sh -c 4 -t 1:00:00 -- bash <this> <tag>
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); W=$(cd "$R/../.." && pwd)
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
bash $H/load.sh $1-a > /dev/null 2>&1
bash $H/load.sh $1-b > /dev/null 2>&1
export JULIA_DEPOT_PATH=$W/wt/ftt1-depot-mftt1:$W/.julia-depot:
J=$W/wt/ftt1-julia/julia
JULIA_MEMBERSHIP_LOG=1 nice -n 10 $J --startup-file=no --project=$W/wt/ftt1-tw -e 't = time(); using TraitWorld; t = time() - t
  s = [ccall(:jl_membership_stat, Csize_t, (Cint,), i) for i in 0:7]
  println(stderr, "# total: load ", round(t, digits = 3), " s; declares replays visits morespec_skips spec_invalidations cache_lowerings latest_only_clears activation_skips = ", Int.(s))' 2> $H/logs/walk-$1.txt
E=$H/env-odecore-ftt1; export JULIA_DEPOT_PATH=$W/wt/ftt1-depot-mftt1:$W/.julia-depot:
nice -n 10 $J --startup-file=no --project=$E -e "using ODECore" > /dev/null 2>&1
nice -n 10 $J --startup-file=no --project=$E $H/gt39.jl ODECore ODECore odecore-ftt1 > $H/logs/cold-odecore-ftt1-$1.txt 2>&1
cat $H/logs/load-$1-a.txt $H/logs/load-$1-b.txt; tail -1 $H/logs/walk-$1.txt
