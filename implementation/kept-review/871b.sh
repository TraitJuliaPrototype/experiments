#!/bin/bash
# 871b.sh: the builder's case `rounds`, with the search for callers taken out (`callers`), and the notes carried by the answers (PATCH=1)
source "$(dirname "$0")/env.sh"; head_of; K=$R/wt/keep-exp/implementation/kept; mkdir -p $R/wt/krv-work/keeps; [ -d $R/wt/krv-work/keeps/Keeps ] || cp -r $K/pkgs/Keeps $R/wt/krv-work/keeps/
export JULIA_LOAD_PATH=@:$R/wt/krv-work/keeps:@stdlib K PH
for p in "" 1; do for b in "" callers; do echo "== PATCH=$p BREAK=$b"; PATCH=$p BREAK=$b jl -e '
include(joinpath(ENV["K"], "cases.jl")); ENV["PATCH"] == "1" && include(joinpath(ENV["PH"], "fix951.jl")); Base.invokelatest(break_rule!, ENV["BREAK"])
Base.invokelatest() do
    for (f, T) in ((handed, (Int,)), (main, (Vector{String},)), (other, (Vector{String},)))
        v = verdict(f, T); (n, found) = rests_on_ended(); println(f, ": ", v[1] ? "accepted" : "refused", ", refusals ", count("unresolved", v[2]), ", resting on ended code ", length(found)); foreach(println, found)
    end
end; flush(stdout); ccall(:_exit, Cvoid, (Cint,), 0)' 2>&1 | cut -c1-500; done; done
