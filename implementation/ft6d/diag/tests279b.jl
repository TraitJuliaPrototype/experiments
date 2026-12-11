# Open issue 279, second probe: a plain package's generic code with `x isa Number`, called by a fully typed module at its
# variable; and a few more of Base's calls
using TraitWorld
module L                       # plain
describe(x) = x isa Number ? x + one(x) : x
end
module M
using TraitWorld
@warn_not_fully_typed @trait_module
import ..L
export d1, d2, d3, d4, d5
d1(x::T) where {T} = (L.describe(x); nothing)
d2(x::T) where {T} = (hcat(x); nothing)
d3(x::T) where {T} = (vcat(x); nothing)
d4(x::T) where {T} = (Base.vect(x); nothing)
d5(x::T) where {T} = (cat(x; dims = 1); nothing)
end
r = check_fully_typed(M; own = true)
for c in r.methods
    println(c.method.name, ": faults ", length(c.faults))
    foreach(f -> println("    FAULT ", first(f.what, 160)), c.faults[1:min(end, 3)])
    foreach(x -> println("    RESTS ", first(x, 160)), c.rests_on[1:min(end, 6)])
end
