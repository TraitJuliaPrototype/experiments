# w197-review: a member whose check fails, reached through the forwarder of a trait that erases by default
# (`@default_dynamic`): `gtwice(FW(n))` boxes the plain member as `Dynamic{Grow}` and runs the method as written at the box.
using TraitWorld
@trait Grow begin
    @default_dynamic
    gsz(x::Grow)::Int
end
struct FW{P}; x::P; end
gsz(w::FW) = 1.5
@implement Grow FW{P} where {P}
gtwice(x::Grow) = 2 * gsz(x)
function @main(args::Vector{String})::Cint
    println(Core.stdout, gtwice(FW(length(args))))
    return Cint(0)
end
