# w197-review: a member whose check fails at a split the run never takes with this input (FW only past 5 arguments):
# compiler §7.6 refuses it where the output's code needs its membership, so the build should refuse it all the same.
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
struct Place; g::Grow; end
function @main(args::Vector{String})::Cint
    p = length(args) > 5 ? Place(FW(length(args))) : Place(GW(length(args)))
    println(Core.stdout, gsz(p.g))
    return Cint(0)
end
