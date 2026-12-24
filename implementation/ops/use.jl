# use.jl : which functions generic numeric code calls on a value it knows as a number only. Sources are parsed, not run: every method with an argument typed by a number's
# abstract type (or a variable under one); each call in its body with such an argument (or such a type) at the top of an operand is counted once per method and form.
#     one.sh use.jl base        (the source groups are below)
const ROOT = let r = @__DIR__; while !isfile(joinpath(r, "env.sh")); r = dirname(r); end; r; end
const NUM = Dict(:AbstractFloat => :float, :Real => :real, :Number => :number, :Integer => :integer, :Signed => :integer, :Unsigned => :integer, :FloatLike => :float, :IntegerLike => :integer, :Arithmetic => :number)
strip_(t) = t isa Expr && t.head === :. && t.args[end] isa QuoteNode ? t.args[end].value : t
kind(t, env) = (t = strip_(t); t isa Symbol ? get(env, t, get(NUM, t, nothing)) : nothing)
const MATH = [:exp, :exp2, :exp10, :expm1, :log, :log2, :log10, :log1p, :sin, :cos, :tan, :sincos, :asin, :acos, :atan, :sinh, :cosh, :tanh, :asinh, :acosh, :atanh, :sinpi, :cospi, :cbrt, :hypot, :sqrt, :floor, :ceil, :round, :trunc, :copysign, :signbit, :sign, :isinteger, :isfinite, :isinf, :nextfloat, :prevfloat, :floatmin, :floatmax, :typemin, :typemax, :div, :rem, :mod, :fld, :cld, :divrem, :gcd, :rem2pi, :ldexp, :significand, :exponent, :muladd, :fma, :isapprox, :float, :Float64, :oneunit]
const N = Dict{Tuple{Symbol,Symbol,String},Set{String}}()       # (group, kind, form) -> methods
const M = Dict{Tuple{Symbol,Symbol},Int}()
short(a, vals, tys) = a isa Symbol ? (haskey(vals, a) ? "x" : haskey(tys, a) ? "T" : "·") : a isa Integer ? "1" : a isa AbstractFloat ? "1.0" : "·"
function walk(ex, vals, tys, found)
    ex isa Expr || return
    ex.head in (:quote, :inert) && return
    if ex.head === :call && strip_(ex.args[1]) isa Symbol
        f = strip_(ex.args[1]); as = Any[a for a in ex.args[2:end] if !(a isa Expr && a.head in (:kw, :parameters))]
        ss = [short(a, vals, tys) for a in as]
        f in MATH && !isempty(vals) && push!(found, (:math, string(f)))        # on any operand: a method on numbers calls it
        if ("x" in ss || "T" in ss) && length(as) <= 3
            for (a, s) in zip(as, ss); s == "x" && push!(found, (vals[a], "$f($(join(ss, ",")))")); s == "T" && push!(found, (tys[a], "$f($(join(ss, ",")))")); end
        end
    elseif ex.head === :comparison
        for i in 1:2:length(ex.args)-2; walk(Expr(:call, ex.args[i+1], ex.args[i], ex.args[i+2]), vals, tys, found); end
    elseif ex.head in (:(+=), :(-=), :(*=), :(/=)); walk(Expr(:call, Symbol(string(ex.head)[1:1]), ex.args...), vals, tys, found)
    end
    foreach(a -> walk(a, vals, tys, found), ex.args)
end
function method!(group, sig, body, where_)
    env = Dict{Symbol,Symbol}(); s = sig
    while s isa Expr && s.head in (:where, :(::)); if s.head === :where; for w in s.args[2:end]; w isa Expr && w.head === :<: && w.args[1] isa Symbol && (k = kind(w.args[2], env); k === nothing || (env[w.args[1]] = k)); end; end; s = s.args[1]; end
    s isa Expr && s.head === :call || return
    vals = Dict{Symbol,Symbol}()
    arg(a) = a isa Expr && a.head === :kw ? arg(a.args[1]) : a isa Expr && a.head === :(::) && length(a.args) == 2 && a.args[1] isa Symbol && (k = kind(a.args[2], env); k === nothing || (vals[a.args[1]] = k))
    foreach(arg, s.args[2:end])
    isempty(vals) && isempty(env) && return
    for k in unique(values(merge(vals, env))); M[group, k] = get(M, (group, k), 0) + 1; end
    found = Set{Tuple{Symbol,String}}(); walk(body, vals, env, found)
    for (k, f) in found; k in (:math,) && (k = :math); push!(get!(() -> Set{String}(), N, (group, k, f)), where_); end
end
function scan(group, ex, file, line = Ref(0))
    ex isa LineNumberNode && (line[] = ex.line; return)
    ex isa Expr || return
    if ex.head === :function && length(ex.args) == 2 || ex.head === :(=) && ex.args[1] isa Expr && ex.args[1].head in (:call, :where, :(::))
        method!(group, ex.args[1], ex.args[2], "$file:$(line[])")
    end
    foreach(a -> scan(group, a, file, line), ex.args)
end
jl(d) = [joinpath(r, f) for (r, _, fs) in walkdir(d) for f in fs if endswith(f, ".jl")]
pk(n) = (d = joinpath(ROOT, ".julia-depot/packages", n); isdir(d) ? jl(joinpath(d, first(readdir(d)), "src")) : String[])
B = joinpath(ROOT, "julia-vanilla")
E = joinpath(@__DIR__, "..")
groups = [:Base => [joinpath(B, "base", f) for f in ("number.jl", "operators.jl", "promotion.jl", "float.jl", "int.jl", "intfuncs.jl", "floatfuncs.jl", "math.jl", "range.jl", "twiceprecision.jl", "reduce.jl", "rational.jl", "complex.jl", "statistics.jl", "sort.jl", "div.jl", "rounding.jl", "special/hyperbolic.jl", "fastmath.jl")],
          :stdlib => reduce(vcat, [jl(joinpath(B, "usr/share/julia/stdlib/v1.13", d, "src")) for d in ("LinearAlgebra", "Statistics", "SparseArrays")]),
          :packages => reduce(vcat, [pk(n) for n in ("StatsBase", "Distributions", "QuadGK", "Roots", "Interpolations", "ColorTypes", "Colors", "GeometryBasics", "FFTA", "KernelDensity", "LogExpFunctions", "StatsFuns", "IntervalSets", "FastInterpolations", "PolynomialRoots", "DataStructures", "StaticArrays", "ForwardDiff", "NNlib")]),
          :ours => vcat([jl(joinpath(E, "comp/plain", p, "src")) for p in ("Uncertain", "Numerics", "RingBuffers", "SortedMaps", "TextTables")]..., jl(joinpath(E, "chk1/first")), jl(joinpath(ROOT, "TraitDifferentialEquations/lib/ODECore/src")), jl(joinpath(ROOT, "TraitTables/src")))]
for (g, fs) in groups, f in fs
    isfile(f) || (println("absent ", f); continue)
    scan(g, Meta.parseall(read(f, String); filename = f), relpath(f, ROOT))
end
println("METHODS\t", join(["$g $k $n" for ((g, k), n) in sort(collect(M))], ", "))
forms = Dict{Tuple{Symbol,String},Dict{Symbol,Int}}()
for ((g, k, f), s) in N; d = get!(() -> Dict{Symbol,Int}(), forms, (k, f)); d[g] = length(s); end
for k in (:float, :real, :number, :integer, :math)
    for ((kk, f), d) in sort([p for p in forms if p[1][1] === k]; by = p -> -sum(values(p[2])))
        sum(values(d)) >= 8 && println("USE\t", k, "\t", f, "\t", sum(values(d)), "\t", join(["$g $(d[g])" for g in (:Base, :stdlib, :packages, :ours) if haskey(d, g)], ", "))
    end
end
