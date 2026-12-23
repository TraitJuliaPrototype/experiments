# The types, the values and the random memberships that the fuzz programs share.
using TraitWorld, Random
const PRE = quote
    using TraitWorld; import Core: All
    @trait Q; @trait R; @trait P{T}; @trait S1 <: Q
    abstract type Ab{T} end; abstract type Ac{T} <: Ab{T} end; abstract type Ad end; abstract type Ae <: Ad end
    struct Ga{T} <: Ac{T} end; struct Gb{T,N} <: Ab{T} end; struct Gc{T} end; struct Gd{T<:Ab} end; struct Ge{T} <: Ae end
    struct A end; struct B <: Ad end; struct C <: Ae end
end
const BND = ["Any", "Integer", "Real", "Union{Int,String}", "AbstractString", "Ab", "Ab{Int}", "Ac", "R", "Q", "Signed"]
const PAR = ["Int", "String", "Ga{Int}", "Ga{String}", "A", "Bool", "Float64", "Union{Int,String}", "Vector{Int}"]
# types for the asked side: families, unions, abstract, tuples, type values
function rtype(rng, d = 2)
    k = rand(rng, 1:(d == 0 ? 9 : 17))
    p() = rand(rng, PAR); b() = rand(rng, BND[1:end-1])
    k <= 2 && return rand(rng, ["A", "B", "C", "Ad", "Ae", "Ab", "Ac", "Int", "Bool", "Integer", "Function", "Nothing", "String"])
    k == 3 && return "Ab{$(p())}"
    k == 4 && return rand(rng, ["Ac{<:$(b())}", "Ab{<:$(b())}", "Ga{<:$(b())}", "Gc{<:$(b())}"])
    k == 5 && return "$(rand(rng, ["Ga", "Gc", "Ge"])){$(p())}"
    k == 6 && return rand(rng, ["Gb{$(p()),$(p())}", "Gb{$(p())}", "Gb{T,T} where T", "Gb{T,Ga{T}} where T", "Gb", "Gb{<:Any,$(p())}"])
    k == 7 && return rand(rng, ["Type", "DataType", "UnionAll", "Type{$(p())}", "Type{<:$(b())}", "Type{Ga}", "Type{<:Ga}"])
    k == 8 && return rand(rng, ["Q", "R", "P", "P{Int}", "S1", "All{Q,R}", "All{Ad,Q}", "All{Ab,R}", "Any"])
    k == 9 && return rand(rng, ["Gd{Ga{Int}}", "Gd{<:Ac}", "Gd", "Gd{<:Ab{Int}}"])
    k <= 11 && return "Union{$(rtype(rng, d-1)),$(rtype(rng, d-1))}"
    k == 12 && return "Tuple{$(rtype(rng, d-1)),$(rtype(rng, d-1))}"
    k == 13 && return "Tuple{Vararg{$(rtype(rng, d-1))}}"
    k == 14 && return "Tuple{$(rtype(rng, d-1)),Vararg{$(rtype(rng, d-1))}}"
    k == 15 && return "Vector{<:$(rtype(rng, d-1))}"
    k == 16 && return "Vector{$(rtype(rng, d-1))}"
    return "NamedTuple{(:a,),<:Tuple{$(rtype(rng, d-1))}}"
end
# a membership: a set and a pattern
function member(rng)
    s = rand(rng, ["Q", "Q", "Q", "R", "R", "P{Int}", "S1"]); b() = rand(rng, BND); p() = rand(rng, PAR); k = rand(rng, 1:16)
    m = k == 1 ? rand(rng, ["A", "B", "C", "Int", "Bool", "String", "Nothing"]) :
        k == 2 ? rand(rng, ["Ad", "Ae", "Ab{T} where {T}", "Ac{T} where {T}", "Integer", "Function"]) :
        k == 3 ? "$(rand(rng, ["Ga", "Gc", "Ab", "Ac", "Ge"])){T} where {T<:$(b())}" :
        k == 4 ? "$(rand(rng, ["Ga", "Gc", "Ab", "Ac", "Ge"])){$(p())}" :
        k == 5 ? rand(rng, ["Gb{T,T} where {T}", "Gb{T,Ga{T}} where {T}", "Gb{T,N} where {T<:$(b()),N}", "Gb{$(p()),N} where {N}", "Gb{T,$(p())} where {T}", "Gb{T,N} where {T<:$(b()),N<:$(b())}", "Gb{Ga{T},T} where {T}"]) :
        k == 6 ? rand(rng, ["Type{$(p())}", "Type{Ga{T}} where {T}", "Type{Ga}", "Type{Ga{T}} where {T<:$(b())}", "Type{Vector{T}} where {T}", "Type{A}"]) :
        k == 7 ? rand(rng, ["R", "S1"]) : k == 8 ? "R" :
        k == 9 ? rand(rng, ["Gd{T} where {T}", "Gd{T} where {T<:Ac}", "Gd{Ga{T}} where {T<:$(b())}"]) :
        k == 10 ? rand(rng, ["Tuple{A,A}", "Tuple{T,T} where {T}", "Tuple{T,Int} where {T<:$(b())}", "Tuple{Vararg{T}} where {T<:$(b())}", "Tuple{A,Vararg{A}}", "Tuple{Ad,Int}"]) :
        k == 11 ? rand(rng, ["Vector{T} where {T<:$(b())}", "Vector{$(p())}", "Vector{Ga{T}} where {T}", "Vector{Vector{T}} where {T<:$(b())}"]) :
        k == 12 ? "NamedTuple{(:a,),T} where {T<:Tuple{$(rand(rng, ["A", "Ad", "R", "Int"]))}}" :
        k == 13 ? "NamedTuple{N,T} where {N,T}" :
        k == 14 ? "Gb{Ga{T},Gc{T}} where {T<:$(b())}" : k == 15 ? "AbstractVector{T} where {T<:$(b())}" : "Ga{Ga{T}} where {T<:$(b())}"
    return s, m
end
const VALS = ["A()", "B()", "C()", "1", "true", "\"s\"", "nothing", "sin", "Ga{Int}()", "Ga{String}()", "Ga{Ga{Int}}()", "Ga{Ga{String}}()", "Ga{A}()", "Ga{Float64}()", "Ga{Bool}()", "Ga{Vector{Int}}()", "Ga{Union{Int,String}}()",
    "Gb{Int,Int}()", "Gb{Int,String}()", "Gb{Int,Ga{Int}}()", "Gb{Ga{Int},Int}()", "Gb{Ga{Int},Gc{Int}}()", "Gb{String,Ga{String}}()", "Gb{A,A}()", "Gb{Ga{String},Gc{String}}()", "Gb{Bool,Float64}()",
    "Gc{Int}()", "Gc{String}()", "Gc{Ga{Int}}()", "Gc{A}()", "Gc{Bool}()", "Ge{Int}()", "Ge{String}()", "Ge{A}()", "Gd{Ga{Int}}()", "Gd{Ga{String}}()", "Gd{Gb{Int,Int}}()", "Gd{Ab{Int}}()",
    "Int", "String", "Bool", "A", "Ga", "Ga{Int}", "Ga{String}", "Vector{Int}", "Vector", "Union{Int,String}", "Type{Int}", "Union{}", "Float64",
    "(A(), A())", "(A(), 1)", "(1, 1)", "(B(), 1)", "(C(), B())", "(Ga{Int}(), 1)", "(Ga{Int}(), Ga{Int}())", "(A(),)", "()", "(1,)", "(Int, 1)", "(\"s\", 1)", "((A(), A()), 1)", "(A(), A(), A())",
    "[1]", "[\"s\"]", "[true]", "[A()]", "[Ga{Int}()]", "[Ga{String}()]", "Ga[Ga{Int}()]", "Real[1]", "Any[1]", "[[1]]", "[[\"s\"]]", "Type[Int]", "Ad[B()]", "Q[]", "R[]", "(a=A(),)", "(a=1,)", "(a=B(),)", "(b=1,)", "(a=Int,)"]
newmod() = (M = Core.eval(Main, :(module $(gensym(:F)) end)); foreach(x -> Core.eval(M, x), PRE.args); M)
ev(M, s) = Core.eval(M, Meta.parse(s))
declare(M, s, m) = try Core.eval(M, Meta.parse("@implement $s $m")); true catch; false end
