# the module's end, first in the session; four edits, each an `isless` of a new type; a second module that sorts (the corpus's row CB86)
using TraitWorld
r1(x) = round(x; digits = 2)
print("the module's end ", r1(@elapsed @eval module S; using TraitWorld; @enforce_fully_typed @trait_module; export g; (g(v::Vector{K})::Vector{K}) where {K <: Comparable} = sort(v); end), " s; edits")
edit(i) = (n = Symbol(:No, i); @eval(struct $n; x::Int; end); @elapsed @eval Base.isless(a::$n, b::$n)::Bool = a.x < b.x)
for i in 1:4; print(" ", r1(edit(i))); end
row = Base.include(Module(), joinpath(@__DIR__, "../must-refuse/rows/cb86_refuse.jl"))
src = row.package
println(" s; row CB86 ", r1(@elapsed try include_string(Main, src) catch e; print("(refused) "); end), " s")
