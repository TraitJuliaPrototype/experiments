# The review of FT-S3, probe S: what the name check of `surface = TraitBase` admits.
#  S1 an alias of Base's function bound in a plain package; S2 `getglobal(Base, :similar)` (a builtin); S3 `+` at
#  `Float64` (IntegerLike's operation admits the name at any type); S4 `Core.eval` reaching Base's function;
#  S5 the control, `similar` by name (must be named).
using TraitWorld
module AliasP; const mysimilar = Base.similar; export mysimilar; end
module SurfP
using TraitWorld, ..AliasP
@warn_not_fully_typed @trait_module surface = TraitBase
s1(v::Vector{Int})::Vector{Int} = mysimilar(v)
s2(v::Vector{Int})::Vector{Int} = getglobal(Base, :similar)(v)
s3(x::Float64, y::Float64)::Float64 = x + y
s4(v::Vector{Int})::Vector{Int} = (Core.eval(Base, :similar))(v)
s5(v::Vector{Int})::Vector{Int} = similar(v)
end
for u in surface_uses(SurfP)
    println("use: ", u)
end
println("S6 `using TraitWorld, TraitBase`: ", try Core.eval(Main, :(module SurfQ; using TraitWorld, TraitBase; end)); "loads" catch e; sprint(showerror, e)[1:min(end, 120)] end)
# which of s1..s4 the package check settles at a declaration (none should be, they are not in the surface)
r = check_fully_typed(SurfP)
println("check_fully_typed(SurfP): fully typed ", isfullytyped(r))
