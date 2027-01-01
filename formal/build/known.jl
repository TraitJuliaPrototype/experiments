# The known cases on the build, in the words of the model (Formal/Known.lean). `Vec{T}` with two fields stands for a vector.
# Each: a package that is checked, a caller that is checked, and the run.
include("common.jl")
mod("""module Base0
using TraitWorld
@enforce_fully_typed @trait_module
export M, S, Vec, OneOf, Adds, plus, Speaks, speak, Splits, pieces, Again, again
struct M end
struct S end
struct Vec{T}; a::T; b::T; end
struct OneOf{U}; held::U; end
@trait Adds begin plus(x::Adds, y::Self)::Self end            # `Self` in two places
@trait Speaks begin speak(x::Speaks)::Int end                 # `Self` alone
@trait Splits begin pieces(x::Splits)::Vec{Self} end          # `Self` inside the result
@trait Again begin again(x::Again)::Self end                  # `Self` as the plain result
plus(x::M, y::M)::M = x
plus(x::S, y::S)::S = x
speak(x::M)::Int = 1
speak(x::S)::Int = 2
pieces(x::M)::Vec{M} = Vec{M}(x, x)
pieces(x::S)::Vec{S} = Vec{S}(x, x)
again(x::M)::M = x
again(x::S)::S = x
plus(x::OneOf{Union{M,S}}, y::OneOf{Union{M,S}})::OneOf{Union{M,S}} = x   # finding 1211: the union held in one type
@implement Adds M; @implement Adds S; @implement Adds OneOf{Union{M,S}}
@implement Speaks M; @implement Speaks S
@implement Splits M; @implement Splits S
@implement Again M; @implement Again S
end""")
using .Base0
const U = Union{M,S}
mod("""module Pk
using TraitWorld, ..Base0
@enforce_fully_typed @trait_module
export add, same1, two, Col, both, usetwo, anon, nar, pk, ps, say, sayanon, first1, dup, wrapc, nsp, ag
function add(v::Vec{T})::T where {T <: Adds}; plus(v.a, v.b); end                            # 1118, with a bound
function same1(x::T, y::T)::T where {T}; x; end
function two(v::Vec{T})::T where {T}; same1(v.a, v.b); end                                   # 1118, without one
@trait Col begin both(c::Col)::Bool end
function yes(x::T, y::T)::Bool where {T}; true; end
function both(v::Vec{T})::Bool where {T}; yes(v.a, v.b); end
@implement Col Vec{T} where {T}
function usetwo(c::Col)::Bool; both(c); end                                     # 1181
function anon(v::Vec{<:Adds})::Adds; plus(v.a, v.b); end                         # 1206
function toint(x::T)::Int where {T}; 1; end
function nar(a::T)::Int where {T}; a isa Adds ? toint(plus(a, a)) : 0; end      # 1182
function pk(x::T, y::T)::T where {T <: Splits}; y; end
function ps(v::Vec{T})::T where {T <: Splits}; pk(v.a, pieces(v.a).a); end      # 1184
function say(v::Vec{T})::Int where {T <: Speaks}; speak(v.b); end               # right at a union and at a box
function sayanon(v::Vec{<:Speaks})::Int; speak(v.b); end
function first1(v::Vec{T})::T where {T}; v.a; end
function dup(x::T)::Vec{T} where {T}; Vec{T}(x, x); end
function nsp(a::T)::Int where {T}; a isa Speaks ? speak(a) : 0; end
function ag(x::T)::T where {T <: Again}; again(x); end
end""")
using .Pk
mod("""module Ca
using TraitWorld, ..Base0, ..Pk
@enforce_fully_typed @trait_module
export cadd, ctwo, cuse, canon, cnar, cps, csay
function cadd(v::Vec{Union{M,S}})::Union{M,S}; add(v); end
function ctwo(v::Vec{Union{M,S}})::Union{M,S}; two(v); end
function cuse(v::Vec{Union{M,S}})::Bool; usetwo(v); end
function canon(v::Vec{Union{M,S}})::Adds; anon(v); end
function cnar(b::Dynamic{Adds})::Int; nar(b); end
function cps(v::Vec{Dynamic{Splits}})::Dynamic{Splits}; ps(v); end
function csay(v::Vec{Union{M,S}})::Int; say(v); end
end""")
using .Ca
v, vm = Vec{U}(M(), S()), Vec{M}(M(), M())
bx(X, x) = Dynamic{X}(x)
println("--- the wrong cases")
tr("1118 add(Vec{U}(M(), S()))", () -> add(v)); tr("1118 through the checked caller", () -> Ca.cadd(v))
tr("1118 two(Vec{U}(M(), S()))", () -> two(v)); tr("1118 through the checked caller", () -> Ca.ctwo(v))
tr("1181 usetwo(Vec{U}(M(), S()))", () -> usetwo(v)); tr("1181 through the checked caller", () -> Ca.cuse(v))
tr("1206 anon(Vec{U}(M(), S()))", () -> anon(v)); tr("1206 through the checked caller", () -> Ca.canon(v))
tr("1182 nar(Dynamic{Adds}(M()))", () -> nar(bx(Adds, M()))); tr("1182 through the checked caller", () -> Ca.cnar(bx(Adds, M())))
w = Vec{Dynamic{Splits}}(bx(Splits, M()), bx(Splits, M()))
tr("1184 ps(Vec of boxes)", () -> ps(w)); tr("1184 through the checked caller", () -> Ca.cps(w))
tr("nar at a member's union: nar(v) for v no Adds", () -> nar(v))
println("--- the right cases")
tr("add(Vec{M}(M(), M()))", () -> add(vm)); tr("two(Vec{M}(M(), M()))", () -> two(vm))
tr("two(Vec{U}(M(), M()))", () -> two(Vec{U}(M(), M())))
tr("usetwo(Vec{M}(M(), M()))", () -> usetwo(vm)); tr("anon(Vec{M}(M(), M()))", () -> anon(vm))
tr("nar(M())", () -> nar(M())); tr("nar(1)", () -> nar(1))
tr("ps(Vec{M}(M(), M()))", () -> ps(Vec{M}(M(), M())))
tr("say(Vec{U}(M(), S()))", () -> say(v)); tr("csay, the same through the checked caller", () -> Ca.csay(v))
tr("sayanon(Vec{U}(M(), S()))", () -> sayanon(v))
tr("say(Vec of boxes of Speaks)", () -> say(Vec{Dynamic{Speaks}}(bx(Speaks, M()), bx(Speaks, S()))))
tr("nsp(Dynamic{Speaks}(S()))", () -> nsp(bx(Speaks, S())))
tr("first1(Vec{U}(M(), S()))", () -> first1(v)); tr("dup(M())", () -> dup(M()))
println("--- what a box does with each kind of operation")
a = bx(Adds, M())
tr("plus(box, box)", () -> plus(a, a)); tr("plus(box, M())", () -> plus(a, M())); tr("plus(M(), box)", () -> plus(M(), a))
tr("again(box)", () -> again(bx(Again, M()))); tr("pieces(box)", () -> pieces(bx(Splits, M())))
tr("ag(box)", () -> ag(bx(Again, M())))
tr("Dynamic{Adds} <: Adds", () -> Dynamic{Adds} <: Adds); tr("Vec{U} <: Col", () -> Vec{U} <: Col); tr("Union{M,S} <: Adds", () -> U <: Adds)
println("--- the union held in one type (finding 1211)")
h = Vec{OneOf{U}}(OneOf{U}(M()), OneOf{U}(S()))
tr("add, two, usetwo, anon at OneOf{U}", () -> (add(h), two(h), usetwo(h), anon(h)))
println("--- a box at an operation with `Self` twice, in checked code that names the box")
mod("""module Cb
using TraitWorld, ..Base0
@enforce_fully_typed @trait_module
cplus(b::Dynamic{Adds})::Adds = plus(b, b)
cagain(b::Dynamic{Again})::Dynamic{Again} = again(b)
end""")
tr("cplus(box): no variable, no test", () -> Main.Cb.cplus(a)); tr("cagain(box)", () -> Main.Cb.cagain(bx(Again, M())))
println("--- a member that joins after the check")
mod("""module Later
using TraitWorld, ..Base0
@trait_module
export Ft
struct Ft end
Base0.plus(x::Ft, y::Ft) = x
@implement Adds Ft
end""")
tr("add(Vec{Ft}), nar(Ft)", () -> (Ft = Main.Later.Ft; (add(Vec{Ft}(Ft(), Ft())), nar(Ft()))))
