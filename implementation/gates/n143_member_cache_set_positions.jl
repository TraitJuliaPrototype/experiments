# Gate (compiler §10.4; finding 357): the cache entry of a method at a set is the call's own types at the set's positions
# only; a position whose declared type names no set is as wide as Julia makes it. `../w352/prog/p357.jl`: `fs(x::Grow,
# @nospecialize(y))` (with `fs(::Grow, ::Int)` beside it) called at `GW` with 200 `Val` types keeps one entry,
# `Tuple{typeof(fs), GW{Int64}, Any}` (on `next` 200); `fv(v::Vector{<:Grow}, @nospecialize(y))` one entry; the invariant
# holds: `fs(GW, 5)` takes the `Int` method (Julia's guard), `fs(FW, …)` raises FW's `ImplementError` (its check fails),
# `GV` passes and gets an entry of its own. The controls: `vs(x::Grow, ys...)` keeps 200 entries as Julia caches it, and
# `fp(x, @nospecialize(y))` (no set) one.
#     julia --project=<TraitWorld> n143_member_cache_set_positions.jl
# project: TraitWorld
const PROG = normpath(joinpath(@__DIR__, "..", "w352", "prog", "p357.jl"))
const PROJ = dirname(Base.active_project())
out = read(ignorestatus(pipeline(`$(Base.julia_cmd()) --startup-file=no --project=$PROJ $PROG`; stderr = stdout)), String)
println(out)
fails = String[]
has(r, why) = occursin(r, out) || push!(fails, why)
has(r"fs at GW over 200 Val types: \[1\]; entries of fs\(::Grow, ::Any\) 1 Tuple\{typeof\(fs\), GW\{Int64\}, Any\}", "fs at GW: not one entry Tuple{typeof(fs), GW{Int64}, Any}")
has(r"fs\(GW, 5\) 3 \(the Int method\); fs\(GW, Val\(1\)\) again 1", "fs(GW, 5) did not take the Int method")
has(r"fs\(FW, Val\(1\)\) dynamic raised ImplementError: FW\{Int64\} cannot be a member of Grow.*again raised ImplementError", "fs at FW did not raise twice")
has(r"fs\(GV, Val\(1\)\) dynamic 1; entries of fs\(::Grow, ::Any\) 2 ", "fs at GV: not 1 with an entry of its own")
has(r"fv at Vector\{GW\} over 200 Val types: \[4\]; entries 1 Tuple\{typeof\(fv\), Vector\{GW\{Int64\}\}, Any\}; fv\(\[FW\]\) dynamic raised ImplementError", "fv: not one entry, or [FW] did not raise")
has(r"vs at GW over 200 Val types: \[5\]; entries 200; vs\(FW\) dynamic raised ImplementError", "vs (the control) changed")
has(r"fp \(no set\) over 200 Val types: \[6\]; entries 1 Tuple\{typeof\(fp\), GW\{Int64\}, Any\}", "fp (plain dispatch, the control) changed")
isempty(fails) || error("n143_member_cache_set_positions: " * join(fails, "; "))
println("n143_member_cache_set_positions: OK")
