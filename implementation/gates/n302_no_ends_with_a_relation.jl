# Gate (stage ends, E-988, finding 750; compiler §5.5): a method that relates two arguments by a variable (`convert(::Type{T}, ::T)`) names no set, yet a
# membership makes it apply to calls that name one. Callers compiled while the member was in no set answer as new code does once it is:
# (1) the user's case: a `Vector{Dose}` stored in a `Vector{Col}` after `@implement Cell Dose`; (2) the user's own relations, each form of the variable at each
# type it takes, with a fallback (a silent wrong answer) and without; (3) one variable at two arguments. (4) A "yes" stays a "yes", and a "no" that the
# membership does not touch stays a "no". (5) A membership ends no caller whose answer it does not change.
# (6) The same where the set is in the call's type and the method names the member (finding 540's form); (7) a method defined twice before the membership.
# On fcec20aeef (1) raises MethodError, (2), (3) and (6) answer the fallback or end by signal 4, (7) stays MethodError.   The programs in full: ../ends/{relate,shapes,sweep,over,callside}.jl
# project: TraitWorld
using TraitWorld
fails = String[]; check(what, ok) = (ok || push!(fails, what); println(ok ? "PASS " : "FAIL ", what))
ask(f) = try Base.invokelatest(f) catch e; e isa Union{MethodError, TypeError} ? :none : rethrow() end
live(f) = Base.specializations(only(methods(f))) |> ms -> all(mi -> isdefined(mi, :cache) && mi.cache.max_world == typemax(UInt), ms)

# (1)
@trait Cell
@implement Cell Int
@trait Col{T}
@implement Col{T} Vector{T} where {T <: Cell}
struct Dose; mg::Float64; end
struct Other; mg::Float64; end
store(c) = (v = Vector{Col}(undef, 1); v[1] = c; length(v))
union_(c) = (v = Vector{Union{Nothing, Col}}(undef, 1); v[1] = c; length(v))
lit(c) = length(Col[c])
const S = (store, union_, lit)
yes = [() -> f([1]) for f in S]; no = [() -> f([Other(1.0)]) for f in S]
@assert all(f -> ask(f) == 1, yes) && all(f -> ask(f) === :none, no)
check("(1) no member yet: no store", all(f -> ask(() -> f(Dose[])) === :none, S))
@implement Cell Dose
for f in S; check("(1) $f after `@implement Cell Dose`", ask(() -> f(Dose[])) == 1); end
check("(4) a yes stays a yes", all(f -> ask(f) == 1, yes))
check("(4) a no stays a no", all(f -> ask(f) === :none, no))

# (2), (3)
struct D; x::Float64; end
struct E; x::Float64; end
@trait X
@trait P{A}
const d = D(1.0)
const RS = [("(::Type{T}, ::T) where T", x -> x), ("(::Type{T}, ::Union{T, Missing}) where T", x -> x), ("(::Type{T}, ::Tuple{T, Int}) where T", x -> (x, 1)),
    ("(::Type{T}, ::Vector{<:T}) where T", x -> [x]), ("(::Type{T}, ::S) where {T, S <: T}", x -> x)]
const TS = (X, P, P{Int}, P{<:Real}, Union{Nothing, X}, Union{Nothing, P})
rows = Any[]
for (i, (sig, w)) in enumerate(RS), fb in (true, false)
    r = Symbol(:r, i, fb ? :f : :n); eval(Meta.parse("$r$sig = 1")); fb && eval(:($r(@nospecialize(a), @nospecialize(b)) = 0))
    for T in TS; push!(rows, ("$r$sig at $T", eval(:(() -> $r($T, $(w(d))))), eval(:(() -> $r($T, $(w(E(1.0)))))), fb ? 0 : :none)); end
end
g(::T, ::T) where T = 1; g(a, b) = 0
push!(rows, ("g(::T, ::T) where T of a value and one more of its type", () -> g(d, d), () -> g(E(1.0), d), 0))
h(x) = 1; h(x::X) = 2; k(x::Ref{Any}) = h(x[])
check("(2) before: no answer is the relation's", all(r -> r[1][1] == 'g' ? ask(r[2]) == 1 : ask(r[2]) == r[4], rows) && all(r -> ask(r[3]) == r[4], rows))
@implement X D
@implement P{Int} D
bad = [r[1] for r in rows if ask(r[2]) != 1]
check("(2) the relations: $(length(rows) - length(bad)) of $(length(rows)) right$(isempty(bad) ? "" : "; wrong: " * join(first(bad, 4), ", "))", isempty(bad))
check("(4) the type in no set: its answers stay", all(r -> ask(r[3]) == r[4], rows))
# (3) the variable takes the set itself, where an argument's type is known as the set alone
@noinline two(v::Vector{X}, y) = g2(v[1], y)
g2(::T, ::T) where T = 1; g2(a, b) = 0
struct D2; x::Float64; end
struct D3; x::Float64; end
@implement X D3
two2(v, y) = two(v, y)
check("(3) before", ask(() -> two2(X[D3(1.0)], D2(1.0))) == 0)
@implement X D2
check("(3) one variable at two arguments answers as new code", ask(() -> two2(X[D2(1.0)], D2(1.0))) == ask(() -> g2(D2(1.0), D2(1.0))) == 1)

# (5)
struct F1; x::Int; end
struct F2; x::Int; end
@trait Y
@trait Q{A}
t(::Type{T}, ::T) where T = 1; t(a, b) = 0
const C = [eval(:(() -> t($T, $(v)))) for T in (X, P, P{Int}, Union{Nothing, X}, Y) for v in (F1(1), 1, "a")]
before = map(ask, C); @assert all(==(0), before) && all(live, C)
@implement Q{Int} F1
@implement Q{Int} Int
check("(5) a membership of another trait ends none of $(length(C)) callers", all(live, C))
@implement X F2
@implement P{Int} F2
check("(5) nor one of another type", all(live, C))
@implement Y F1
check("(5) one of its own ends the one caller it changes", count(!live, C) == 1 && map(ask, C) == [i == 13 ? 1 : 0 for i in eachindex(C)])
# (6) the set is in the call's own type, by a type's declaration or a bound, and the method names the member: directly, through a supertype, by a variable
@trait W
struct G1; x::Int; end
struct G0; x::Int; end
@implement W G0
abstract type AS{T} end
struct Su{T <: W} <: AS{T}; x::Int; end
struct Ve{T <: W} <: AbstractVector{T}; x::Int; end
Base.size(::Ve) = (0,)
c1(::AS{G1}) = 1; c1(x) = 0
c2(::AbstractVector{G1}) = 1; c2(x) = 0
c3(::Type{T}, ::AS{T}) where T = 1; c3(a, b) = 0
c4(::AS{T}, ::Vector{T}) where T = 1; c4(a, b) = 0
c5(::Any, ::T, ::Su{T}) where T = 1; c5(a, b, c) = 0
const B = Ref{Any}(nothing)
const SIDE = [("c1", () -> c1(B[]::Su), T -> Su{T}(1)), ("c2 at Ve", () -> c2(B[]::Ve), T -> Ve{T}(1)), ("c2 at a vector", () -> c2(B[]::Vector{<:W}), T -> T[]),
    ("c3", () -> c3(G1, B[]::Su), T -> Su{T}(1)), ("c4", () -> c4(B[]::Su, G1[]), T -> Su{T}(1)), ("c5", () -> c5(1, G1(1), B[]), T -> Su{T}(1))]
at(T) = [(B[] = v(T); ask(f)) for (_, f, v) in SIDE]
check("(6) another member: the method at the member is not taken", all(==(0), at(G0)))
# (7) a method defined twice, as at the prompt: the first keeps its entry in the table
e(x::W) = 1
e(x::W) = 2
e2(::Type{T}) where {T <: W} = 1
e2(::Type{T}) where {T <: W} = 2
const TWICE = [() -> e(G1(1)), () -> e2(G1), () -> e(G0(1)), () -> e2(G0)]
check("(7) before", map(ask, TWICE) == [:none, :none, 2, 2])
@implement W G1
after = Base.invokelatest(at, G1); check("(6) after: $(join([n for ((n, _, _), r) in zip(SIDE, after) if r != 1], ", "))", all(==(1), after))
check("(6) another member still is not", all(==(0), Base.invokelatest(at, G0)))
check("(7) a method defined twice, after", map(ask, TWICE) == [2, 2, 2, 2])
isempty(fails) || (println("n302_no_ends_with_a_relation: FAILED: ", length(fails)); exit(1))
println("n302_no_ends_with_a_relation: OK")
