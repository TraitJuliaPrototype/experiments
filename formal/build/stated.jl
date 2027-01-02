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
mod("""module I
using TraitWorld, ..Base0
@enforce_fully_typed @trait_module
export In, isin, has, hasT, hasX
@trait In begin isin(x::In, v::Vec{Self})::Int end
isin(x::M, v::Vec{M})::Int = 1
isin(x::S, v::Vec{S})::Int = 2
@implement In M; @implement In S
function has(v::Vec{Union{M,S}})::Int; isin(v.a, v); end
function hasT(v::Vec{T})::Int where {T <: In}; isin(v.a, v); end
function hasX(v::Vec{In})::Int; isin(v.a, v); end
end""")
if isdefined(Main, :I)
    unions(I)
    tr("has(Vec{U}(M(), S()))", () -> I.has(v)); tr("hasT(Vec{M}(M(), M()))", () -> I.hasT(vm)); tr("hasT(Vec{U}(M(), S()))", () -> I.hasT(v)); tr("hasX(Vec{In}(M(), S()))", () -> I.hasX(Vec{I.In}(M(), S())))
end
println("--- a trait grows: a checked caller that knows `x::X` alone, and a box (traits §10.6)")
for second in ("", "op2(x::X, y::Self)::Int")
    n = isempty(second) ? "G1" : "G2"
    mod("""module $n
using TraitWorld, ..Base0
@enforce_fully_typed @trait_module
export X, op, keep1, hand, first2$(isempty(second) ? "" : ", op2")
@trait X begin op(x::X)::Int; $second end
op(x::M)::Int = 1
op(x::S)::Int = 2
$(isempty(second) ? "" : "op2(x::M, y::M)::Int = 1\nop2(x::S, y::S)::Int = 2")
@implement X M; @implement X S
function keep1(x::T)::T where {T <: X}; x; end
function hand(x::X)::X; keep1(x); end
function first2(v::Vec{T})::T where {T <: X}; v.a; end
end""")
    G = getfield(Main, Symbol(n)); b(x) = Dynamic{G.X}(x)
    tr("$n.hand(box)", () -> G.hand(b(M()))); tr("$n.first2(Vec of boxes)", () -> G.first2(Vec{Dynamic{G.X}}(b(M()), b(S())))); tr("$n.first2(Vec{U})", () -> G.first2(v))
end
