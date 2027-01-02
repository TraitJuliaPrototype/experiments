# The cases of Cases.lean on the build: the same programs, and what rules.jl says of each call under each rule.
using TraitWorld
include("rules.jl"); const R = Rules; const B = R.B
include_string(Main, """
module Cs
using TraitWorld
@warn_not_fully_typed @trait_module
export M, S, Vec, Speaks, speak, Num, add, Quiet, join2, Col, both, Col1, both1, ColA, bothA, first1, same1, two, twoann, say, firstnum, addnum, firstquiet, joinquiet, joinann, keepnum, usetwo, useone, useann
struct M end
struct S end
struct Vec{T}; a::T; b::T; end
@trait Speaks begin speak(x::Speaks)::Int end
@trait Num begin add(x::Num, y::Self)::Self end
@trait Quiet begin join2(x::Quiet, y::Self)::Self end
speak(x::M)::Int = 1
speak(x::S)::Int = 2
add(x::M, y::M)::M = x
add(x::S, y::S)::S = x
join2(x::M, y::M)::M = x
join2(x::S, y::S)::S = x
@implement Speaks M; @implement Speaks S
@implement Num M; @implement Num S
@implement Quiet M; @implement Quiet S
function first1(v::Vec{T})::T where {T}; v.a; end
function same1(x::T, y::T)::T where {T}; x; end
function two(v::Vec{T})::T where {T}; same1(v.a, v.b); end
function twoann(v::Vec{T})::T where {T}; same1(v.a, v.b); end
function say(v::Vec{T})::Int where {T <: Speaks}; speak(v.b); end
function firstnum(v::Vec{T})::T where {T <: Num}; v.a; end
function addnum(v::Vec{T})::T where {T <: Num}; add(v.a, v.b); end
function firstquiet(v::Vec{T})::T where {T <: Quiet}; v.a; end
function joinquiet(v::Vec{T})::T where {T <: Quiet}; join2(v.a, v.b); end
function joinann(v::Vec{T})::T where {T <: Quiet}; join2(v.a, v.b); end
function keepnum(x::T)::T where {T <: Num}; x; end
@trait Col1 begin both1(c::Col1)::Any end
function both1(v::Vec{T})::Any where {T}; v.a; end
@implement Col1 Vec{T} where {T}
function useone(c::Col1)::Any; both1(c); end
@trait Col begin both(c::Col)::Any end
function both(v::Vec{T})::Any where {T}; same1(v.a, v.b); end
@implement Col Vec{T} where {T}
function usetwo(c::Col)::Any; both(c); end
@trait ColA begin bothA(c::ColA)::Any end
function bothA(v::Vec{T})::Any where {T}; same1(v.a, v.b); end
@implement ColA Vec{T} where {T}
function useann(c::ColA)::Any; bothA(c); end
end
module Cs2        # (callers of another package: inside one the shipped check reads a call at known types through the method)
using TraitWorld, ..Cs
@warn_not_fully_typed @trait_module
export callfirst, callann
function callfirst(v::Vec{Union{M,S}})::Union{M,S}; first1(v); end
function callann(v::Vec{Union{M,S}})::Union{M,S}; twoann(v); end
end""", "cs.jl")
using .Cs, .Cs2
const U = Union{M,S}
const ANN = (:twoann, :joinann, :bothA)
bx(X) = Dynamic{X}
# the case, the method called, its argument's type, the methods of the program (the definitions that may be refused)
const CASES = [
  ("first1 at a union", first1, Vec{U}, [first1]), ("first1 at one type", first1, Vec{M}, [first1]), ("first1 at a type that holds a union", first1, Vec{Vec{U}}, [first1]),
  ("two at a union", two, Vec{U}, [two]), ("two annotated, at a union", twoann, Vec{U}, [twoann]), ("two annotated, at one type", twoann, Vec{M}, [twoann]), ("two annotated, at a type that holds a union", twoann, Vec{Vec{U}}, [twoann]),
  ("say at a union", say, Vec{U}, [say]), ("say at boxes", say, Vec{bx(Speaks)}, [say]),
  ("firstnum at a union", firstnum, Vec{U}, [firstnum]), ("firstnum at boxes", firstnum, Vec{bx(Num)}, [firstnum]), ("addnum at one type", addnum, Vec{M}, [addnum]), ("addnum at a union", addnum, Vec{U}, [addnum]),
  ("firstquiet at a union", firstquiet, Vec{U}, [firstquiet]), ("firstquiet at boxes", firstquiet, Vec{bx(Quiet)}, [firstquiet]), ("joinquiet at one type", joinquiet, Vec{M}, [joinquiet]), ("joinquiet annotated, at a union", joinann, Vec{U}, [joinann]),
  ("keepnum at a box", keepnum, bx(Num), [keepnum]),
  ("a family whose method takes a union", useone, Vec{U}, [both1, useone]), ("a family whose method needs one type", usetwo, Vec{U}, [both, usetwo]), ("the same, annotated", useann, Vec{U}, [bothA, useann]), ("the same, annotated, at one type", useann, Vec{M}, [bothA, useann]),
  ("a checked caller at a union, of first1", callfirst, Vec{U}, [first1, callfirst]), ("a checked caller at a union, of twoann", callann, Vec{U}, [twoann, callann])]
onbox(p) = p isa Type && p <: Union{Dynamic,TraitWorld.Compiled}        # (the forwarding methods that `@trait` writes)
only1(f) = only(m for m in methods(f) if !onbox(Base.unwrap_unionall(m.sig).parameters[2]))
Base.invokelatest() do
    for (n, f, A, fs) in CASES, r in (:today, :B, :C, :Ci, :S, :O)
        D = R.decide(R.RULES[r], map(only1, fs); stated = Any[R.STATED; Num], annotated = (m, v) -> m.name in ANN)
        tt = Tuple{typeof(f),A}
        refused = r in (:S, :O) && any(m -> !isempty(R.asked(D, m)), map(only1, fs)) || any(m -> !(m.sig isa UnionAll) && Base.isdispatchtuple(m.sig) && (r === :B ? !R.line_passes(m, m.sig) : r !== :today && !isempty(R.unmet(D, R.reading(D, m, Symbol[])))), map(only1, fs))
        s = refused ? "refused" : (m = R.lets_in(D, f, (A,))[1]) === nothing ? "no method" : r === :B && !R.line_passes(m, tt) ? "line" : "taken"
        println("CASE\t$n\t$r\t$s")
    end
end
