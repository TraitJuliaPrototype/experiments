# two families of traits, one under the other at some parameters: which pairs come out ordered, and what a call at a member of both takes
using TraitWorld
ms(a, b) = (Int(Base.morespecific(a, b)), Int(Base.morespecific(b, a))); at(f, x) = try Base.invokelatest(f, x) catch e; e isa MethodError ? :ambiguous : e end
@trait P{T}; @trait P2{T}; @implement P{Int} P2{Int}                    # one instance
@trait G{T}; @trait G2{T}; @implement G{T} G2{T} where {T}              # every parameter
@trait H; @trait H2{T}; @implement H H2{T} where {T<:Real}              # some parameters
@trait K{T}; @trait K2{T}; @implement K{Vector{T}} K2{T} where {T}      # the parameter changed
for (n, a, b) in (("P2{Int}, P{Int}      a subset", P2{Int}, P{Int}), ("P2{F}, P{F}          none", P2{Float64}, P{Float64}), ("P2{Int}, P{F}        none", P2{Int}, P{Float64}), ("P2, P                none", P2, P),
    ("G2{Int}, G{Int}      a subset", G2{Int}, G{Int}), ("G2, G                a subset", G2, G), ("G2{Int}, G           a subset", G2{Int}, G), ("G2{Int}, G{F}        none", G2{Int}, G{Float64}), ("G2{<:Real}, G{<:Real}  a subset", G2{<:Real}, G{<:Real}),
    ("H2{Int}, H           a subset", H2{Int}, H), ("H2{String}, H        none", H2{String}, H), ("H2, H                none", H2, H), ("K2{Int}, K{Vector{Int}}  a subset", K2{Int}, K{Vector{Int}}), ("K2{Int}, K{Int}      none", K2{Int}, K{Int}))
    println(rpad(n, 36), ms(Tuple{a}, Tuple{b}), "  in Vector{<:}: ", ms(Tuple{Vector{<:a}}, Tuple{Vector{<:b}}))
end
println("T in both arguments   a subset      ", ms(Tuple{G2{T},T} where T, Tuple{G{T},T} where T), ms(Tuple{G2{T},Int} where T<:Real, Tuple{G{T},Any} where T))
struct M1 end; @implement P2{Float64} M1; @implement P{Float64} M1; struct M2 end; @implement H2{String} M2; @implement H M2
f(::P2{Float64}) = 2; f(::P{Float64}) = 1; h(::H2{String}) = 2; h(::H) = 1
println("a call at a member of both, no subset: ", (at(f, M1()), at(h, M2())))
