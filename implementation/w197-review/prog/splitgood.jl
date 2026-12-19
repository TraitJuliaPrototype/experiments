# w197-review: split.jl with members that hold only (GW{P}, HW{P}): an operation's call at a value typed by its trait (a
# field `g::Grow`). A session prints 2 (one argument) or 3 (three); a binary should print the same.
using TraitWorld
@trait Grow begin
    gsz(x::Grow)::Int
end
struct GW{P}; x::P; end
gsz(w::GW) = 2
@implement Grow GW{P} where {P}
struct HW{P}; x::P; end
gsz(w::HW) = 3
@implement Grow HW{P} where {P}
struct Place; g::Grow; end
function @main(args::Vector{String})::Cint
    p = length(args) > 2 ? Place(HW(length(args))) : Place(GW(length(args)))
    println(Core.stdout, gsz(p.g))
    return Cint(0)
end
