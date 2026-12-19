# m305 review: `../w194/pattern/p_rounds.jl`'s program as a trimmed build: a member whose operation stores a member one
# level deeper at a trait's place, in a branch the run never takes. The build's checks leave the deeper members past
# the bound; does the build keep a call left to dispatch (the verifier would name it), and does the binary run?
using TraitWorld
@trait Grow begin
    gsz(x::Grow)::Int
end
struct GW{P}; x::P; end
struct Place; g::Grow; end
const DEEPER = Ref(false)
gsz(w::GW) = DEEPER[] ? gsz(Place(GW(w)).g) : 1
@implement Grow GW{P} where {P}
function @main(args::Vector{String})::Cint
    p = Place(GW(length(args)))
    println(Core.stdout, gsz(p.g))
    return Cint(0)
end
