# project: TraitWorld
# Gate (traits §14.1; E-1034): `check_fully_typed(M; unions = true)` says which methods take a union for a type variable they name, and of each other one the
# line that needs one type. Each answer is shown by a run at a union. The check as shipped asks none of it.
using TraitWorld
fails = 0; ok(c, what) = (c || (global fails += 1; println("WRONG ", what)); c)
Core.eval(Main, Meta.parse("""module U
using TraitWorld
@enforce_fully_typed @trait_module
export Vec, M, X, op, len, first1, two, pair1, both, app, mk, callspair, callslen, zer, ad, swap, conv, idx, dictf, me, kw, mix, rec
struct M end
struct Vec{T}; a::T; b::T; end
@trait X begin op(x::X)::M end
op(x::M)::M = x
@implement X M
function len(v::Vector{T})::Int where {T}; length(v); end
function first1(v::Vector{T})::T where {T}; v[1]; end
function two(x::T, y::T)::T where {T}; x; end
function pair1(v::Vector{T})::T where {T}; two(v[1], v[2]); end
function both(v::Vector{T})::Vec{T} where {T}; Vec{T}(v[1], v[2]); end
function me(v::Vector{T})::Vec{T} where {T}; Vec(v[1], v[2]); end
function app(v::Vector{T}, x::T)::Vector{T} where {T}; push!(v, x); end
function mk(::Type{T}, n::Int)::Vector{T} where {T}; Vector{T}(undef, n); end
function callspair(v::Vector{T})::T where {T}; pair1(v); end
function callslen(v::Vector{T})::T where {T}; app(v, first1(v)); v[2]; end
function zer(v::Vector{T})::T where {T<:FloatLike}; s = zero(T); for x in v; s += x; end; s; end
function ad(v::Vector{T})::M where {T<:X}; op(v[1]); end
function swap(v::Vector{T})::Vector{T} where {T}; (v[1], v[2]) = (v[2], v[1]); v; end
function conv(v::Vector{T})::Vector{T} where {T}; map(x -> x, v); end
function idx(v::Vector{T}, p::Callable{Tuple{T},Bool})::Vector{T} where {T}; filter(p, v); end
function dictf(ks::Vector{K}, vs::Vector{V})::Dict{K,V} where {K,V}; d = Dict{K,V}(); for i in eachindex(ks); d[ks[i]] = vs[i]; end; d; end
function kw(v::Vector{T}; from::T = v[1])::Vector{T} where {T}; T[from, v[1]]; end
function mix(v::Vector{K}, w::Vector{V})::V where {K,V}; push!(v, v[1]); two(w[1], w[2]); end
function rec(v::Vector{T}, n::Int)::T where {T}; n == 0 ? v[1] : rec(v, n - 1); end
end"""))
const V = Union{Int,String}; const F = Union{Float64,Float32}
const v = V[1, "a"]
# the methods that need one type: the variable, a word of the line said, and a call that raises there at a union
const ONE = Dict(:pair1 => (:T, "two", () -> U.pair1(v)), :me => (:T, "Vec", () -> U.me(v)), :callspair => (:T, "calls `pair1`", () -> U.callspair(v)),
                 :zer => (:T, "zero", () -> U.zer(F[1.0, 2.0f0])), :mix => (:V, "two", () -> U.mix(v, v)))
# the others take one: a call
const TAKE = Dict(:len => () -> U.len(v), :first1 => () -> U.first1(v), :both => () -> U.both(v), :app => () -> U.app(copy(v), "b"), :mk => () -> U.mk(V, 2),
                  :callslen => () -> U.callslen(copy(v)), :ad => () -> U.ad(Union{U.M}[U.M()]), :swap => () -> U.swap(copy(v)), :conv => () -> U.conv(v),
                  :idx => () -> U.idx(v, x -> x isa Int), :dictf => () -> U.dictf(v, v), :kw => () -> U.kw(v; from = "b"), :rec => () -> U.rec(v, 2))
r = check_fully_typed(U; unions = true)
ok(isfullytyped(r), "the package passes")
ok(check_fully_typed(U).unions === nothing, "off as shipped")
seen = Symbol[]
for u in r.unions
    n = u.method.name; n in (:kwcall,) && (n = :kw)
    push!(seen, n)
    if haskey(ONE, n)
        (var, word, call) = ONE[n]
        ok([p.first for p in u.vars if !(p.first in u.open)] == [var], "$n needs one type for $var: open $(u.open)")
        ok(occursin(word, TraitWorld.Bounds.one_type_line(u)), "$n: $(TraitWorld.Bounds.one_type_line(u))")
        ok(try call(); false catch e; e isa MethodError end, "$n raises at a union")
    else
        ok(haskey(TAKE, n), "$n is known here")
        ok(length(u.open) == length(u.vars), "$n takes a union: $(TraitWorld.Bounds.takes_unions(u) ? "" : TraitWorld.Bounds.one_type_line(u))")
        ok(try TAKE[n](); true catch e; println(sprint(showerror, e)); false end, "$n runs at a union")
    end
end
ok(issubset(union(keys(ONE), keys(TAKE)), seen), "each method is asked: $(setdiff(union(keys(ONE), keys(TAKE)), seen))")
ok(!(:two in seen), "a variable at arguments alone is never a union")
s = sprint(show, MIME("text/plain"), r)
ok(occursin("need one type", s), "the report says it")
println(fails == 0 ? "n455_which_methods_take_a_union: OK" : "n455_which_methods_take_a_union: FAILED: $fails"); fails == 0 || exit(1)
