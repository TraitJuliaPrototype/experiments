# m305 review: as rounds.jl, but the run goes down `length(args)` levels (3 for `a b c`): it reaches GW^1 to GW^4.
using TraitWorld
@trait Grow begin
    gsz(x::Grow)::Int
end
struct GW{P}; x::P; end
struct Place; g::Grow; end
const LEVELS = Ref(0)
gsz(w::GW) = LEVELS[] > 0 ? (LEVELS[] -= 1; 1 + gsz(Place(GW(w)).g)) : 1
@implement Grow GW{P} where {P}
function @main(args::Vector{String})::Cint
    LEVELS[] = length(args)
    p = Place(GW(length(args)))
    println(Core.stdout, gsz(p.g))
    return Cint(0)
end
