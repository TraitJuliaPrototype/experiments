# effect.jl's cases that a program compiled ahead can hold: each printed as what the caller sees.
#     julia --project=<TraitWorld> effect_build.jl <path of the program to make>
using TraitWorld
const CN = Callable{Tuple{Vector{Float64}}, Nothing}
const CU = Callable{Tuple{Vector{Float64}}, Union{Nothing, Int}}
f!(v::Vector{Float64}) = @. v = 2v
nop(v::Vector{Float64}) = nothing
three(v::Vector{Float64}) = 3
bad(v::Vector{Float64}) = throw(ArgumentError("its own"))
see(::Nothing) = "nothing"
see(x::Int) = "an Int"
see(x::Vector{Float64}) = "a vector"
@noinline taken(h::CN, v::Vector{Float64}) = see(h(v))
@noinline elem(hs::Vector{CN}, i::Int, v::Vector{Float64}) = see(hs[i](v))
@noinline elemu(hs::Vector{CU}, i::Int, v::Vector{Float64}) = see(hs[i](v))
apply1(h, v) = h(v)
@noinline passed(hs::Vector{CN}, i::Int, v::Vector{Float64}) = see(apply1(hs[i], v))
struct Held; h::CN; end
@noinline field(s::Held, v::Vector{Float64}) = see(s.h(v))
@noinline split(h::CN, w::CU, b::Bool, v::Vector{Float64}) = b ? see(h(v)) : see(w(v))
P(n, g) = println(Core.stdout, n, ": ", try g() catch e; e isa TypeError ? "raises TypeError" : e isa ArgumentError ? "raises ArgumentError" : "raises" end)
function main(args::Vector{String})
    v = [1.0]
    fs, us = CN[f!, nop, three, bad], CU[three, nop, bad]
    P("an argument", () -> taken(f!, v)); P("an argument, an Int", () -> taken(three, v)); P("a wrapper", () -> taken(compiled_for(f!), v))
    for i in 1:4
        P("element", () -> elem(fs, i, v)); P("passed on", () -> passed(fs, i, v))
    end
    for i in 1:3; P("element, Union", () -> elemu(us, i, v)); end
    P("a field", () -> field(Held(f!), v))
    P("a branch", () -> split(f!, three, length(args) == 0, v))
    P("a branch, Union", () -> split(f!, three, length(args) > 0, v))
    println(Core.stdout, "the vector: ", v[1])
    return 0
end
if isempty(ARGS)
    main(String[])
else
    make_executable(main, ARGS[1])
end
