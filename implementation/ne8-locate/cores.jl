# ne8-locate: ../ne7/cores.jl, then the calls typed at their constants (finding 355's trial): how many, how many change,
# by the function called, over both cores' eight checks.
include(joinpath(@__DIR__, "..", "ne7", "cores.jl"))
rows = TraitWorld.Bounds.CONST_ROWS
ch = [r for r in rows if r[4] isa Type && r[4] !== r[3]]
println("constants: ", length(rows), " calls with a constant whose result at the types is not concrete, ", length(ch), " of them narrower at the constants; unique ",
        length(unique(r -> (r[1], r[2], r[3], r[4]), rows)), ", ", length(unique(r -> (r[1], r[2], r[3], r[4]), ch)))
by = Dict{Any,Int}(); for r in unique(r -> (r[1], r[2], r[3], r[4]), ch); k = Base.unwrap_unionall(r[2]).parameters[1]; by[k] = get(by, k, 0) + 1; end
for (k, n) in sort(collect(by); by = x -> -x[2]); println("  narrower: ", k, " ", n); end
println("  no answer: ", count(r -> !(r[4] isa Type), rows))
