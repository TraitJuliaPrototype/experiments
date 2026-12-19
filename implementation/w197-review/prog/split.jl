# w197-review: a member whose check fails, reached through a split: a value typed by its trait (a field `g::Grow`), an
# operation's call at it (`gsz(p.g)`). `FW{P}` fails (its `gsz` returns a Float64 where Int is declared), `GW{P}` holds.
# With 3 arguments the run takes FW; in a session the call raises the member's ImplementError.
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
    p = length(args) > 2 ? Place(FW(length(args))) : Place(GW(length(args)))
    println(Core.stdout, gsz(p.g))
    return Cint(0)
end
