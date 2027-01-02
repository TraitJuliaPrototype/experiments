# E-1035: an operation at the type, and one with `Self` inside another argument (`Formal/Stated.lean`, the last section but one), on the
# build, with today's check and with the option `unions = true` of stage `open`. And the smallest programs against S and O as worded, as far as
# today's language can say them: `@enforce_concrete_only T` is the annotation.
include("common.jl")
known = read(joinpath(@__DIR__, "known.jl"), String)
mod(match(r"mod\(\"\"\"(module Base0.*?\nend)\"\"\"\)"s, known)[1])
using .Base0
const U = Union{M,S}
v, vm = Vec{U}(M(), S()), Vec{M}(M(), M())
unions(m) = println("          with `unions = true`: ", first(replace(try sprint(show, MIME("text/plain"), TraitWorld.check_fully_typed(m; unions = true)) catch e; errline(e) end, "\n" => " | "), 900))
println("--- an operation at the type, `zero1(Self)`")
mod("""module Z
using TraitWorld, ..Base0
@enforce_fully_typed @trait_module
export Zero, zero1, zeroof, zeroat
@trait Zero begin zero1(::Type{Self})::Self end
zero1(::Type{M})::M = M()
zero1(::Type{S})::S = S()
@implement Zero M; @implement Zero S
function zeroof(v::Vec{T})::T where {T <: Zero}; zero1(T); end
function zeroat(t::Type{T})::T where {T <: Zero}; zero1(t); end
end""")
unions(Z)
tr("zeroof(Vec{M}(M(), M()))", () -> Z.zeroof(vm)); tr("zeroof(Vec{U}(M(), S()))", () -> Z.zeroof(v)); tr("zeroat(Union{M,S})", () -> Z.zeroat(U))
println("--- an operation with `Self` inside another argument, `isin(x, v::Vec{Self})`")
for (n, def) in (("has", "function has(v::Vec{Union{M,S}})::Int; isin(v.a, v); end"), ("hasT", "function hasT(v::Vec{T})::Int where {T <: In}; isin(v.a, v); end"), ("hasX", "function hasX(v::Vec{In})::Int; isin(v.a, v); end"))
    mod("""module I$n
using TraitWorld, ..Base0
@enforce_fully_typed @trait_module
export In, isin, $n
@trait In begin isin(x::In, v::Vec{Self})::Int end
isin(x::M, v::Vec{M})::Int = 1
isin(x::S, v::Vec{S})::Int = 2
@implement In M; @implement In S
$def
end""")
    n == "hasX" && unions(getfield(Main, Symbol("I", n)))
end
tr("has(Vec{U}(M(), S()))", () -> Ihas.has(v)); tr("hasT(Vec{M}(M(), M()))", () -> IhasT.hasT(vm)); tr("hasT(Vec{U}(M(), S()))", () -> IhasT.hasT(v)); tr("hasX(Vec{In}(M(), S()))", () -> IhasX.hasX(Vec{IhasX.In}(M(), S())))
println("--- a trait grows: a box at a variable under the trait, before and after the trait has an operation on two `Self` (traits §10.6)")
for (k, second) in enumerate(("", "op2(x::X, y::Self)::Int")), (n, more) in (("G", ""), ("B", "function boxed(x::Dynamic{X})::Dynamic{X}; keep1(x); end"), ("T", k == 1 ? "" : "function twice(x::T)::Int where {T <: X}; op2(x, x); end\nfunction hand2(x::X)::Int; twice(x); end"))
    n == "T" && k == 1 && continue
    mod("""module $n$k
using TraitWorld, ..Base0
@enforce_fully_typed @trait_module
export X, op, keep1, hand, first2$(k == 1 ? "" : ", op2")$(n == "B" ? ", boxed" : n == "T" ? ", twice, hand2" : "")
@trait X begin op(x::X)::Int; $second end
op(x::M)::Int = 1
op(x::S)::Int = 2
$(k == 1 ? "" : "op2(x::M, y::M)::Int = 1\nop2(x::S, y::S)::Int = 2")
@implement X M; @implement X S
function keep1(x::T)::T where {T <: X}; x; end
function hand(x::X)::X; keep1(x); end
function first2(v::Vec{T})::T where {T <: X}; v.a; end
$more
end""")
    G = getfield(Main, Symbol(n, k)); b(x) = Dynamic{G.X}(x)
    if n == "G"
        tr("G$k.hand(box)", () -> G.hand(b(M()))); tr("G$k.first2(Vec of boxes)", () -> G.first2(Vec{Dynamic{G.X}}(b(M()), b(S())))); tr("G$k.first2(Vec{U})", () -> G.first2(v))
    elseif n == "B"
        tr("B$k.boxed(box)", () -> G.boxed(b(M())))
    else
        tr("T$k.hand2(M())", () -> G.hand2(M())); tr("T$k.hand2(box)", () -> G.hand2(b(M()))); tr("T$k.twice(box)", () -> G.twice(b(M())))
    end
end
println("--- a caller that is read after a narrower method came, and before")
for (n, both) in (("L1", false), ("L2", true))
    mod("""module $n
using TraitWorld, ..Base0
@enforce_fully_typed @trait_module
export X, op, g, f, h
@trait X begin op(x::X)::Int end
op(x::M)::Int = 1
op(x::S)::Int = 2
@implement X M; @implement X S
function g(x::T)::T where {T}; x; end
$(both ? "function g(x::T)::T where {T <: X}; x; end" : "")
function f(x::T)::T where {T}; x isa X ? g(x) : x; end
function h(v::Vec{X})::Vec{X}; v isa X ? k(v) : v; end
function k(x::T)::T where {T <: X}; x; end
$(both ? "function k(v::Vec{<:X})::Any; v; end" : "")
end""")
    G = getfield(Main, Symbol(n))
    tr("$n.f(M())", () -> G.f(M())); tr("$n.h(Vec{X}(M(), S()))", () -> G.h(Vec{G.X}(M(), S())))
end
