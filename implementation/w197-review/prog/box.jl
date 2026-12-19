# w197-review: a member whose check fails, reached through a box: `Dynamic{Grow}(FW(n))`, an operation's call at the box
# (its forwarding method opens it when it runs; in a build, a split over the members by use of the box's object).
using TraitWorld
@trait Grow begin
    gsz(x::Grow)::Int
end
struct FW{P}; x::P; end
gsz(w::FW) = 1.5
@implement Grow FW{P} where {P}
function @main(args::Vector{String})::Cint
    d = Dynamic{Grow}(FW(length(args)))
    println(Core.stdout, gsz(d))
    return Cint(0)
end
