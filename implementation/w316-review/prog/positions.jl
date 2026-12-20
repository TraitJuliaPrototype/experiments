# w316-review (E-680): the ways a failed member's result survives on the fix, as a trimmed program: a method whose
# signature names the set inside a Union, inside a Tuple, as a vector's element, and a vararg at the set. The rule
# (traits §5.10, §16; compiler §7.6): a build refuses the program and names the member where its code needs the
# membership. `main(args)` takes the way from its first argument and prints its result.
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
ug(x::Union{Nothing, Grow}) = x === nothing ? 0 : gsz(x)
struct TPlace; t::Tuple{Grow, Int}; end
va(xs::Grow...) = gsz(xs[1])
vecel(v::Vector{<:Grow}) = gsz(v[1])
function @main(args::Vector{String})::Cint
    n = length(args)
    w = isempty(args) ? "uarg" : args[1]
    if w == "uarg"
        println(Core.stdout, ug(FW(n)))
    elseif w == "tfield"
        println(Core.stdout, gsz(TPlace((FW(n), 1)).t[1]))
    elseif w == "vecw"
        println(Core.stdout, vecel([FW(n)]))
    else
        println(Core.stdout, va(FW(n), GW(n)))
    end
    return Cint(0)
end
