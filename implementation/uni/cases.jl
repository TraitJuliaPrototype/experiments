# E-1012: small functions, each alone in a checked module A, asked five ways at a union:
#   second   the second reading, closed over its calls (`Bounds.union_verdict`): the proposed rule
#   caller   today: whether a checked module B whose function makes the call is refused
#   program  today: `fully_typed` of the call, and the calls without a method it counts and does not refuse
#   read     the other rule (at_types.jl), first part: the engine at the call's own types
#   asked    its second part: what a build says of the call at its own types, a call that no method takes counted at Julia's types too
#   runs     what it does, or raises
#     julia cases.jl
using TraitWorld
include("at_types.jl")
const B = TraitWorld.Bounds; const TW = TraitWorld
short(x, n = 170) = first(replace(string(x), r"\s+" => " ", r"Main\.A\d+\." => "", r"TraitWorld\.(StandIns\.)?Opaque[_{]\d+(_under_([A-Za-z]{1,9})[A-Za-z0-9]*|\})" => s"S\3"), n)
const MF = "Union{Missing,Float64}[1.0, missing, 2.0]"; const IS = "Union{Int,String}[1, \"b\", 2]"; const I3 = "Union{Int,Missing,String}[1, missing, \"b\"]"; const I4 = "Union{Int,Missing,String,Symbol}[1, missing, \"b\", :c]"
const FF = "Union{Float64,Float32}[1.0, 2f0]"
CASES = [
 ("finding 1118: a dictionary made from a value", "(f(v::Vector{T})::Int) where {T} = (d = Dict(v[1] => 0); for x in v; d[x] = 1; end; length(d))", ["($MF,)", "($IS,)"]),
 ("the same, its type written", "(f(v::Vector{T})::Int) where {T} = (d = Dict{T,Int}(v[1] => 0); for x in v; d[x] = 1; end; length(d))", ["($MF,)", "($IS,)"]),
 ("a vector made from a value", "(f(v::Vector{T})::Int) where {T} = (w = [v[1]]; for x in v; push!(w, x); end; length(w))", ["($MF,)", "($IS,)"]),
 ("the same, typed", "(f(v::Vector{T})::Int) where {T} = (w = T[v[1]]; for x in v; push!(w, x); end; length(w))", ["($MF,)", "($IS,)"]),
 ("count, show, copy, reverse", "(f(v::Vector{T})::Int) where {T} = (string(v[1]); push!(copy(v), v[1]); Int(v[end] === v[1]) + count(x -> x === missing, v))", ["($MF,)", "($IS,)", "($I3,)", "($I4,)"]),
 ("equality of two values", "(f(v::Vector{T})::Bool) where {T} = isequal(v[1], v[2])", ["($MF,)", "($IS,)", "($I3,)", "($I4,)"]),
 ("equality, a bound", "(f(v::Vector{T})::Bool) where {T <: Base.Equatable} = v[1] == v[2]", ["(Union{Int,Float64}[1, 2.5],)", "(Union{Int,String}[1, \"b\"],)"]),
 ("order", "(f(v::Vector{T})::Bool) where {T <: Comparable} = isless(v[1], v[2])", ["(Union{Int,Float64}[1, 2.5],)", "(Union{Int,String}[1, \"b\"],)"]),
 ("order, by sort", "(f(v::Vector{T})::Vector{T}) where {T} = sort(v)", ["($MF,)", "($IS,)", "(Union{Int,Float64}[1, 2.5],)", "([1im, 2im],)"]),
 ("sum", "(f(v::Vector{T})::T) where {T <: FloatLike} = (s = zero(v[1]); for x in v; s = s + x; end; s)", ["($FF,)"]),
 ("sum, from zero(T)", "(f(v::Vector{T})::T) where {T <: FloatLike} = (s = zero(T); for x in v; s = s + x; end; s)", ["($FF,)"]),
 ("two values to one variable", "g(a::T, b::T) where {T} = 1\n(f(v::Vector{T})::Int) where {T} = g(v[1], v[2])", ["($MF,)", "($IS,)"]),
 ("two values as written types", "g(a, b) = 1\n(f(v::Vector{T})::Int) where {T} = g(v[1], v[2])", ["($MF,)", "($IS,)", "($I3,)", "($I4,)"]),
 ("a test narrows", "(f(v::Vector{T})::Float64) where {T} = (s = 0.0; for x in v; x isa Floatable && (s += Float64(x)); end; s)", ["($MF,)", "($IS,)", "($I3,)", "($I4,)"]),
 ("a callee's body raises", "g(v::Vector{T}) where {T} = (w = [v[1]]; push!(w, v[2]); 1)::Int\n(f(v::Vector{T})::Int) where {T} = g(v)", ["($MF,)", "($IS,)"]),
 ("nothing read", "(f(v::Vector{T})::Int) where {T} = length(v)", ["($MF,)", "($I4,)"]),
]
function main()
    n = 0
    for (name, body, argss) in CASES
        n += 1; println("== ", name, "\n     ", replace(body, "\n" => "\n     "))
        A = Symbol("A$n")
        try Core.eval(Main, Meta.parse("module $A\nusing TraitWorld\n@enforce_fully_typed @trait_module\nexport f\n$body\nend")) catch e; println("   A refused: ", short(sprint(showerror, e), 500)); continue end
        M = Base.invokelatest(getglobal, Main, A); Base.invokelatest(one_, M, A, n, argss)
    end
end
function one_(M, A, n, argss)
    f = getglobal(M, :f); m = only(methods(f, M))
    v = B.union_verdict(m); println("   second\t", v[1], v[2] === nothing ? "" : string("\t", v[2].kind, " ", short(v[2].what)))
    # a caller that is generic itself and names the union: `f(::Vector{Union{Missing,T}})`, the engine's reading there
    S = B.inside_types(B.check_signatures_of(m)[1].sig)[1]
    g = try B.substitute(B.check_signatures_of(m)[1].sig, IdDict{Any,Any}(S => Union{Missing,S})) catch; nothing end
    g === nothing || (e = Base.invokelatest(AtTypes.engine, m, g); println("   read at Vector{Union{Missing,T}}, T open\t", e[1], e[2] === nothing ? "" : string("\t", e[2].kind, " ", short(e[2].what))))
    for (k, args) in enumerate(argss)
        println("   at ", args)
        c = try Core.eval(Main, Meta.parse("module B$(n)_$k\nusing TraitWorld, ..$A\n@enforce_fully_typed @trait_module\nexport g\ng()::Nothing = (f$args; nothing)\nend")); "passes" catch e; "REFUSED\t" * short(split(sprint(showerror, e isa LoadError ? e.error : e), "\n"; limit = 3)[min(end, 2)], 260) end
        println("     caller\t", c)
        vals = Base.invokelatest(Core.eval, Main, Meta.parse(args)); ts = map(typeof, vals)
        r = Base.invokelatest(TW.fully_typed, f, ts); println("     program\t", isfullytyped(r) ? "fully typed" : "not fully typed", ", counted elsewhere: ", length(r.nomethods_elsewhere))
        t = @elapsed (e = Base.invokelatest(AtTypes.engine, m, Tuple{typeof(f), ts...})); println("     read\t", e[1], e[2] === nothing ? "" : string("\t", e[2].kind, " ", short(e[2].what)), "\t", round(t; digits = 2), " s")
        t = @elapsed (a = Base.invokelatest(AtTypes.build, Tuple{typeof(f), ts...})); println("     asked\t", a[1], "\t", short(a[2]), "\t", round(t; digits = 2), " s")
        println("     runs\t", try short(repr(Base.invokelatest(f, vals...))) catch e; "RAISES " * short(sprint(showerror, e), 120) end)
        flush(stdout)
    end
end
isdefined(Main, :isfullytyped) || (const isfullytyped = TW.isfullytyped)
Base.invokelatest(main)
