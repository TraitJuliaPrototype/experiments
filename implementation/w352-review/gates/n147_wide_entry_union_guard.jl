# Gate, proposed (compiler §5.5, §5.3; finding 368; fails on `next` 4d0484c6b0 and on w352 21ea90d40f): the wide entry of an
# unspecialized method guards every more specific method that meets it. `f(x::Union{Grow, Int})` beside `f(x::Grow)`: an Int
# takes the Union's method, whatever was called before.
#     julia --project=<TraitWorld> n147_wide_entry_union_guard.jl
# project: TraitWorld
using TraitWorld
include(joinpath(@__DIR__, "..", "prog", "pkgs", "RP", "src", "defs.jl"))
f(x::Union{Grow, Int}) = 4; f(@nospecialize(x::Grow)) = 2; f(@nospecialize(x)) = 3
r = [Base.invokelatest(f, x) for x in Any[1, "s", 'c', 1.0, 1]]
r == [4, 3, 3, 3, 4] || error("n147_wide_entry_union_guard: f at Int, String, Char, Float64, Int gives $r, not [4, 3, 3, 3, 4]")
println("n147_wide_entry_union_guard: OK")
