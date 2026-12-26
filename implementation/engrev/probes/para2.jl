include("lib.jl")
D = "@trait Tr begin\n    op1(t::Tr)::Int\nend\n"
bod(k) = k == 1 ? "return f(x)" : k == 2 ? "return 1" : k == 3 ? "return x isa Tr ? op1(x) : 0" : "return x == x ? f(x) : 0"
for (i, (bd, k)) in enumerate([("T<:Base.Equatable", 1), ("T<:Base.Equatable", 2), ("T", 2), ("T<:Base.Equatable", 3), ("T", 3), ("T", 1), ("T<:Tr", 2), ("T<:Base.Equatable", 4)])
    println("-- bound $bd, body: ", bod(k))
    mod("A$i", "export Tr, op1, g\n$(D)function g(x::T, f::Callable{Tuple{T},Int})::Int where {$bd}\n    $(bod(k))\nend")
    mod("B$i", "using ..A$i\nimport ..A$i: op1\nexport P1\nstruct P1{E}\n    a::Int\n    e::E\nend\nfunction Base.:(==)(p::P1{E}, q::P1{E})::Bool where {E}\n    return p.a == q.a\nend\n@implement Base.Equatable P1{E} where {E}\nfunction op1(p::P1{E})::Int where {E}\n    return p.a\nend\n@implement Tr P1{E} where {E}")
    typed("A$i.g(B$i.P1(1, 2.5), (z -> 1))"; n = 420); run("A$i.g(B$i.P1(1, 2.5), (z -> 1))")
end
