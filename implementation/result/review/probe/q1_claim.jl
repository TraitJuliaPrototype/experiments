# Question 1: the wrong claim itself, on the base and on the stage.
using TraitWorld
module KnP; using TraitWorld; @trait_module; export Tbl
@trait Tbl begin; Base.getindex(x::Tbl, i::Int)::Int; end; end
println("@implement Tbl Vector{Any}: ", try Core.eval(KnP, :(@implement Tbl Vector{Any})); "accepted" catch e; "refused: " * first(replace(sprint(showerror, e), "\n" => " "), 260) end)
