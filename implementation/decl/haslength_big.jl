# decl, an older fault, on the base too: `HasLength` at a range whose length is no `Int`. one.sh haslength_big.jl <label>; the base: LIB=wt/sc2-tw JT=wt/chk4-julia
using TraitWorld
module N; using TraitWorld
@enforce_fully_typed @trait_module
g(r::HasLength)::Int = Int(length(r))
k(r::HasLength)::Int = length(r) + 1 > 0 ? 1 : 2
m(r::HasLength)::Bool = length(r) > 1
end
for f in (N.g, N.k, N.m), r in (big(1):big(2), Int128(1):Int128(2))
    try println(f, repr(Base.invokelatest(f, r))) catch e; println(f, first(sprint(showerror, e), 150)) end
end
