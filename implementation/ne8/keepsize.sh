#!/bin/bash
# ne8 (E-722): what a kept verdict adds to an image and to its load, at ODECore's size: a package that checks ODECore while
# it is precompiled and keeps the verdict of its passing entries (KEEP=1) or not (KEEP=0). The image's size, and the
# load's time in new processes, alternating.
#     tools-local/onnode.sh -c 4 -t 0:40:00 -m 24G -- bash wt/ne8-exp/implementation/ne8/keepsize.sh <label>
source "$(dirname "$0")/common.sh"
W=$R/wt/ne8-depot-keepsize-$1; rm -rf $W; mkdir -p $W/KBig/src $W/env
cat > $W/KBig/Project.toml <<'X'
name = "KBig"
uuid = "5a1c1d2e-93b4-5b7e-8f10-2f6d3b9e8a11"
version = "0.1.0"
[deps]
ODECore = "dde65c3d-a5a2-4c0b-ae11-c816328cb47b"
TraitWorld = "7a3c1e52-9b4d-4f6e-8a21-5d0c3b9e7f14"
X
cat > $W/KBig/src/KBig.jl <<'X'
module KBig
using TraitWorld, ODECore
const B = TraitWorld.Bounds
const K = TraitWorld._outside_the_image() do
    ms = Method[v.method for v in B.check_bounds(ODECore).verdicts if v.verdict === :pass]
    K = B.Kept()
    t = @elapsed B.check_bounds(ODECore; ms, keep = nothing)
    B.reset!()
    t = @elapsed B.check_bounds(ODECore; ms, keep = nothing); B.reset!()
    u = @elapsed B.check_bounds(ODECore; ms, keep = K)
    println(stderr, "KBig: ", length(K.entries), " entries, ", length(K.lookups), " lookups, ", length(K.code), " code, ", length(K.bindings), " bindings, ", count(e -> !e.sure, K.entries), " not sure; the check ", round(1000t), " ms, keeping ", round(1000u), " ms")
    K.index = nothing
    B.drop_code!()
    get(ENV, "KEEP", "") == "1" ? K : nothing
end
end
X
{ header
  for k in 0 1; do
    cp -r $W/env $W/env$k; export JULIA_DEPOT_PATH=$W/depot$k:$DEPOT:$R/.julia-depot:
    sed 's|^\[deps\]|[deps]\nKBig = "5a1c1d2e-93b4-5b7e-8f10-2f6d3b9e8a11"|' $H/env/Project.toml > $W/env$k/Project.toml; cp $H/env/Manifest.toml $W/env$k/
    printf '\n[[deps.KBig]]\ndeps = ["ODECore", "TraitWorld"]\npath = "%s"\nuuid = "5a1c1d2e-93b4-5b7e-8f10-2f6d3b9e8a11"\nversion = "0.1.0"\n' $W/KBig >> $W/env$k/Manifest.toml
    KEEP=$k $J --project=$W/env$k -e 'using KBig' 2>&1 | grep "KBig:\|rror"
    echo "KEEP=$k image: $(ls -l $W/depot$k/compiled/v1.13/KBig/ | awk '/\.(ji|so)$/ {print $5}' | tr '\n' ' ') bytes"
  done
  for r in 1 2 3 4 5; do for k in 0 1; do
    JULIA_DEPOT_PATH=$W/depot$k:$DEPOT:$R/.julia-depot: $J --project=$W/env$k -e 'using TraitWorld, ODECore; t = @elapsed (using KBig); print("load KEEP='$k': ", round(1000t; digits = 1), " ms")'; 
    [ $k = 1 ] && JULIA_DEPOT_PATH=$W/depot$k:$DEPOT:$R/.julia-depot: $J --project=$W/env$k -e 'using KBig; B = KBig.B; t = @elapsed (e = B.ended_entries(KBig.K)); u = @elapsed B.ended_entries(KBig.K); print("; whether it holds in a new process: ", round(1000t; digits = 1), " ms, again ", round(1000u; digits = 2), " ms, ", length(e), " ended")'
    echo; done; done; } 2>&1 | filt | cut -c1-500 | tee $H/logs/keepsize-$1.log
