# w197-review: as split.jl, but through a method at the set (`gtwice(x::Grow) = 2 * gsz(x)`) called at the value typed
# by its trait: the call that does not know its argument's member runs the method's instance at the set, whose operation
# branches over the members (compiler §7.6).
using TraitWorld
@trait Grow begin
    gsz(x::Grow)::Int
end
struct FW{P}; x::P; end
gsz(w::FW) = 1.5
@implement Grow FW{P} where {P}
struct GW{P}; x::P; end
gsz(w::GW) = 2
@implement Grow GW{P} where {P}
gtwice(x::Grow) = 2 * gsz(x)
struct Place; g::Grow; end
function @main(args::Vector{String})::Cint
    p = length(args) > 2 ? Place(FW(length(args))) : Place(GW(length(args)))
    println(Core.stdout, gtwice(p.g))
    return Cint(0)
end
