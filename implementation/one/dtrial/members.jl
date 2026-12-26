# the trial of D with memberships and the library: hand-written modules; the mark is the name (T¹).
using TraitWorld
const TW = TraitWorld
q(label, f) = println(rpad(label, 92), " ", try sprint(show, Base.invokelatest(f)) catch e; string("raises ", first(split(sprint(showerror, e), "\n"))) end)
const U = Union{Int,Float64}
module Col1                                  # finding 1181's case, with the mark
using TraitWorld
@warn_not_fully_typed @trait_module
export Col, two, usetwo, first2
@trait Col begin two(c::Col)::Int end
@implement Col Vector{T¹} where {T¹} begin two(c) = samelen(c, c) end
(samelen(a::Vector{T¹}, b::Vector{T¹})::Int) where {T¹} = length(a) + length(b)
usetwo(c::Col)::Int = two(c)
(first2(v::Vector{T¹})::T¹) where {T¹ <: Additive} = v[1] + v[2]
end
module Col0                                  # the same with no mark: today
using TraitWorld
@warn_not_fully_typed @trait_module
export Col, two, usetwo, first2
@trait Col begin two(c::Col)::Int end
@implement Col Vector{T} where {T} begin two(c) = samelen(c, c) end
(samelen(a::Vector{T}, b::Vector{T})::Int) where {T} = length(a) + length(b)
usetwo(c::Col)::Int = two(c)
end
for M in (Col0, Col1), V in (Vector{Int}, Vector{U}, Vector{Any}, Vector{Union{Missing,Int}})
    q("$(nameof(M)): $V is a member; usetwo(it)", () -> (V <: M.Col, V() isa M.Col, try M.usetwo(V()) catch e; first(split(sprint(showerror, e), "\n")) end))
end
q("Col1: the message at a script's call", () -> (try Col1.usetwo(U[1, 2.0]) catch e; sprint(showerror, e) end))
q("Vector <: Col0.Col, Vector <: Col1.Col", () -> (Vector <: Col0.Col, Vector <: Col1.Col))
q("first2 at one type", () -> Col1.first2([1, 2])); q("first2 at a union (first2 is plain Julia's trap)", () -> Col1.first2(U[1, 2.0]))
verdicts(M) = for v in Base.invokelatest(TW.Bounds.check_bounds, M).verdicts
    println("   ", rpad(string(v.method.name), 10), " ", v.verdict, "  rt=", v.rt); for f in v.faults; println("        fault ", f.kind, ": ", first(string(f.what), 400)); end
end
println("--- the checks' verdicts"); verdicts(Col0); verdicts(Col1)
println("--- a checked caller that gives a union (by a value, by a variable, by a constructor in braces)")
module Callers
using TraitWorld, ..Col1
@warn_not_fully_typed @trait_module
export Own, byvalue, byvar, bybraces, unmarked, marked, one
struct Own{T}; v::Vector{T}; Own{T¹}() where {T¹} = new{T¹}(T¹[]); end
byvalue(v::Vector{Union{Int,Float64}})::Int = usetwo(v)
byvar(v::Vector{Union{Int,Float64}})::Int = Col1.samelen(v, v)
bybraces()::Own{Union{Int,Float64}} = Own{Union{Int,Float64}}()
(unmarked(v::Vector{T})::Int) where {T} = usetwo(v)
(marked(v::Vector{T¹})::Int) where {T¹} = usetwo(v)
one(v::Vector{Int})::Int = usetwo(v)
end
verdicts(Callers)
println("--- Base's containers in Base's traits, not marked")
module It
using TraitWorld
@warn_not_fully_typed @trait_module
export same, viatrait, isone1, usefirst
(same(a::T¹, b::T¹)::Int) where {T¹} = 1
(isone1(v::Vector{T¹})::Int) where {T¹} = 1
(viatrait(c::Iterable{T¹})::Int) where {T¹} = 1
(usefirst(c::Iterable{T¹})::Int) where {T¹ <: Additive} = (n = 0; for x in c; y = x + x; n += 1; end; n)
end
verdicts(It)
module Units
using TraitWorld
export Meters, Seconds
for T in (:Meters, :Seconds)
    @eval begin
        struct $T; v::Float64; end
        Base.:+(a::$T, b::$T) = $T(a.v + b.v); Base.:-(a::$T, b::$T) = $T(a.v - b.v); Base.:-(a::$T) = $T(-a.v)
        Base.zero(::$T) = $T(0.0); Base.zero(::Type{$T}) = $T(0.0)
    end
end
@implement Additive Meters; @implement Additive Seconds
end
using .Units
module Routes                                # ways of a union into a checked method, Base's memberships holding at every element type
using TraitWorld
@warn_not_fully_typed @trait_module
export named, anonymous, anonvec, open_, closed_, inner
(named(c::Indexable{T¹})::Int) where {T¹ <: Additive} = (c[1] + c[2]; 0)     # the trait's own parameter, a variable of the method
anonymous(c::Indexable{<:Additive})::Int = (c[1] + c[2]; 0)                  # the same with a variable that has no name (not marked in the trial)
anonvec(c::Vector{<:Additive})::Int = (c[1] + c[2]; 0)
(inner(c::Indexable{T¹})::Int) where {T¹} = 1
open_(c::Indexable)::Int = inner(c)                                          # a value known as `Indexable`: its parameter is not said
end
verdicts(Routes)
const MS = Union{Meters,Seconds}
short(f, x) = try Base.invokelatest(f, x) catch e; first(first(split(sprint(showerror, e), "\n")), 110) end
for f in (:named, :anonymous, :anonvec, :inner, :open_), (w, x) in (("Vector{Meters}", [Meters(1), Meters(2)]), ("Vector{Union}", MS[Meters(1), Seconds(2)]), ("Vector{Any}", Any[Meters(1), Seconds(2)]), ("a box of Indexable{Union}", Dynamic{Indexable{MS}}(MS[Meters(1), Seconds(2)])))
    println(rpad("$f at $w", 60), " ", short(getglobal(Routes, f), x))
end
println("--- a second membership for the mixed elements the module wants")
module Miss
using TraitWorld
@warn_not_fully_typed @trait_module
export Column, ncells
@trait Column{T} begin T = eltype(Self); ncells(c::Column)::Int; cellof(c::Column{T}, i::Int)::T end
@implement Column{T¹} Vector{T¹} where {T¹} begin ncells(c) = length(c); cellof(c, i) = c[i] end
@implement Column{Union{Missing,T¹}} Vector{Union{Missing,T¹}} where {T¹} begin ncells(c) = length(c); cellof(c, i) = c[i] end
end
for V in (Vector{Int}, Vector{Union{Missing,Int}}, Vector{Missing}, Vector{Union{Missing,Int,Float64}}, Vector{Any})
    q("Miss: $V <: Column; ncells", () -> (V <: Miss.Column, try Miss.ncells(V()) catch e; typeof(e) end))
end
