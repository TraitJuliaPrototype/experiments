# every_at.jl <every-<arm>.tsv> [<shard> <of>]: the calls of every.jl's table that pass, run at item types whose methods differ (an `Option`, a union with `missing`, an abstract type, a `Some`,
# a type): is what Julia answers of the type the check took? One line for each that is not: `WRONG <function> <call> <bound> <stated> | <item type>: a <type>`, and `RAISES …` for a `MethodError`.
# every.jl asks the same calls at one item type with no method of its own: it cannot see a rule of the check (rows.jl's tables) that holds only for Base's default method.
#     tools-local/onnode.sh -c 24 -m 90G -t 0:30:00 -- bash every_at.sh
using TraitWorld
const SH, OF = length(ARGS) >= 3 ? (parse(Int, ARGS[2]), parse(Int, ARGS[3])) : (0, 1)
struct Key; n::Int; end
Base.isless(a::Key, b::Key) = isless(a.n, b.n)
const ITEMS = Any[Option{Int}[1, missing, 3], Option{Int}[2, 1, 3], Option{String}["a", "b", missing], Union{Int,Missing}[1, missing, 3], Union{Int,Nothing}[2, nothing, 3], Any[1, "a", 2.5], Real[1, 2.5, 3], Any[Some(1), nothing, :a], Any[2, 1, missing],
    DataType[Int, String, Int], Any[Int, 2, String], [[2], [1, 3], [2]], Vector[[1], ["a"], [2]], Int8[1, 2, 3], [true, false, true], ["b", "a", "c"], [:b, :a, :c], [(1, 2), (0, 1), (1, 2)], [1 => 2, 0 => 1, 1 => 2], [1.5, NaN, 2.5], [1//2, 1//3, 2//1], ['a', 'b', 'c'], [nothing, nothing, nothing], [missing, missing, missing]]
const FLOATS = Any[Float16[1.5, 2.5, 0.5], BigFloat[1.5, 2.5, 0.5], [1.5, NaN, -0.0]]
function at(name, call, R, X)
    # (a variable that stands at values alone, `x::T, y::T`, is their own type)
    occursin(r"\b[vwumqshdepT]\b", call) || (X = (Z = typeof(X[1]); Y = Z[x for x in X if typeof(x) === Z]; Z[Y[1], Y[min(end, 2)], Y[end]]))
    M, T, a, b = Module(), eltype(X), Key(1), Key(2)
    for (k, x) in (:T => T, :K => Key, :v => copy(X), :w => copy(X), :u => copy(X), :m => reshape(T[X[1], X[3], X[2], X[1]], 2, 2), :q => reshape(T[X[1], X[3], X[2], X[1]], 2, 2), :s => Set{T}(X), :h => Set{T}(X), :d => Dict{Key,T}(a => X[1], b => X[2]), :e => Dict{Key,T}(b => X[1]), :p => Pair{Key,T}(a, X[1]), :k => a,
                   :t => (X[1], X[2]), :x => X[1], :y => X[2], :z => X[3], :i => 1, :j => 2, :r => 1:2, :b => [true, false, true])
        Core.eval(M, Expr(:(=), k, QuoteNode(x)))
    end
    occursin("d, e, h", call) && Core.eval(M, :(h = $(Dict{Key,T}(Key(3) => X[2])))); occursin("s, u", call) && Core.eval(M, :(u = $(Set{T}(X[1:1]))))
    Core.eval(M, :(using TraitWorld))
    S = try Core.eval(M, Meta.parse(R)) catch; return nothing end
    r = try redirect_stdio(() -> Some{Any}(Core.eval(M, Expr(:call, Meta.parse(name), Meta.parse("($call,)").args...))); stdout = devnull, stderr = devnull)
    catch e; return e isa MethodError ? ("RAISES", string("no ", e.f)) : nothing end
    # (a result outside the written type is converted to it, as the function's return does)
    something(r) isa S && return nothing
    return try convert(S, something(r)) isa S; nothing catch; ("WRONG", string("a ", typeof(something(r)))) end
end
for (i, l) in enumerate(eachline(ARGS[1]))
    i % OF == SH || continue
    c = split(l, '\t'); (length(c) >= 5 && c[5] == "pass") || continue
    for X in (c[3] == "T<:FloatLike" ? FLOATS : ITEMS)
        c[3] == "T<:Comparable" && !(eltype(X) <: Base.Comparable) && continue
        r = at(String(c[1]), String(c[2]), String(c[4]), X)
        r === nothing || println(join((r[1], c[1:4]..., eltype(X), r[2]), '\t'))
    end
end
println("done")
