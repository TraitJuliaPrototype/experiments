# two passed packages, and the member's check instance at run time refuses the member at a function that asks for its trait
include("lib.jl")
try_(c) = (r = try repr(Base.invokelatest(include_string, Main, c)) catch e; "RAISES " * clean(first(sprint(showerror, unwrap_(e)), 1500)) end; println("    $c => ", r))
P = "export P1\nstruct P1{E}\n    a::Int\n    e::E\nend\nfunction Base.:(==)(p::P1{E}, q::P1{E})::Bool where {E}\n    return p.a == q.a\nend\n@implement Base.Equatable P1{E} where {E}\n"
P2 = replace(P, "{E}" => "", " where {E}" => "", "e::E" => "e::Float64")
for (i, (what, body, p)) in enumerate([("Box1(x, i) where x is typed by the argument, a loop before it", "    for w in v\n    end\n    return Box1(x, 2)", P), ("no loop", "    return Box1(x, 2)", P), ("a struct with no parameter", "    return Box1(x, 2)", P2), ("Box1{T}(x, 2)", "    return Box1{T}(x, 2)", P)])
    println("-- ", what)
    mod("A$i", "export Box1, g\nstruct Box1{T}\n    v::T\n    n::Int\nend\nfunction g(x::T, u::Union{Nothing,T}, f::Callable{Tuple{T},Int}, v::Vector{T})::Box1{T} where {T<:Base.Equatable}\n$body\nend\n")
    mod("B$i", p); mod("D$i", "using ..A$i, ..B$i\nexport h\nfunction h(a::Int)::Int\n    return g(P1(a, 2.5), nothing, z -> 1, [P1(a, 0.5)]).n\nend"; n = 400)
    try_("A$i.g(B$i.P1(1, 2.5), nothing, (z -> 1), [B$i.P1(1, 2.5)])"); typed("A$i.g(B$i.P1(1, 2.5), nothing, (z -> 1), [B$i.P1(1, 2.5)])"; n = 120); isdefined(Main, Symbol("D$i")) && try_("D$i.h(1)")
end
