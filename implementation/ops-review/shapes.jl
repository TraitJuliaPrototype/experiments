# shapes.jl : an owner's own number in 14 shapes. What `@implement FloatLike` writes at each, and each plain call whose result differs before and after it (a raise that becomes a value is listed apart).
using TraitWorld
const OPTS = get(ENV, "INFER", "yes") == "no"       # the number's module declares `infer=false`, as Plots' stack did
const SHAPES = [(s, p, fam) for s in (:Any, :Number, :Real, :AbstractFloat) for p in (:none, :self, :float) for fam in (false, true) if !(s === :Any && p !== :none)]
function define(k, s, p, fam)
    T = fam ? :(S{V}) : :S; wh(ex) = fam ? Expr(:where, ex, :(V <: AbstractFloat)) : ex
    own(call, body) = Expr(:(=), wh(call), body)
    M = Symbol(:M, k); mk(v) = fam ? :(S{V}($v)) : :(S($v)); F = fam ? :V : :Float64
    prom = p === :none ? [] : [own(:(Base.promote_rule(::Type{$T}, ::Type{Int})), p === :self ? T : F),
                               own(:(Base.convert(::Type{$T}, x::Int)), mk(:($F(x))))]
    p === :float && push!(prom, own(:(Base.convert(::Type{$F}, x::$T)), :(x.v)))       # a number with a unit-like part: beside an `Int` it is a plain float
    Core.eval(Main, Expr(:toplevel, Expr(:module, true, M, Expr(:block,
        :(using TraitWorld), OPTS ? :(Base.Experimental.@compiler_options infer=false) : nothing,
        fam ? :(struct S{V <: AbstractFloat} <: $s; v::V; S{V}(v::AbstractFloat) where {V <: AbstractFloat} = new{V}(V(v)); end) : :(struct S <: $s; v::Float64; end),
        [own(:(Base.$g(a::$T, b::$T)), mk(:($g(a.v, b.v)))) for g in (:+, :-, :*, :/)]...,
        [own(:(Base.$g(a::$T, b::$T)), :($g(a.v, b.v))) for g in (:(==), :isequal, :<, :<=, :isless)]...,
        own(:(Base.hash(a::$T, h::UInt)), :(hash(a.v, h))),
        own(:(Base.zero(::Type{$T})), mk(:(zero($F)))), own(:(Base.zero(::$T)), mk(:(zero($F)))), own(:(Base.one(::$T)), mk(:(one($F)))),
        [own(:(Base.$g(a::$T)), mk(:($g(a.v)))) for g in (:abs, :sqrt, :eps, :typemax)]...,
        own(:(Base.isnan(a::$T)), :(isnan(a.v))), own(:(Base.oftype(::$T, x::Int)), mk(:($F(x)))), own(:(Base.oftype(::$T, x::Float64)), mk(:($F(x)))),
        prom...))))
    M
end
const VALS = (0.0, -0.0, 1.0, -2.5, 3.0, 1e200, 1e-200, 9007199254740992.0, Inf, -Inf, NaN)
const NS = (0, 1, 3, -2, 9007199254740993, typemin(Int))
const UN = (-, inv, abs2, sign, float, iszero, isfinite, isinf)
const BI = (+, -, *, /, <, <=, max, min, hypot)
show1(v) = hasfield(typeof(v), :v) ? string(typeof(v) in (Float64, Float32) ? "" : "S", "(", v.v, ")") : string(repr(v), "::", typeof(v))
ask(f, a...) = try show1(Base.invokelatest(f, a...)) catch e; string("raises ", nameof(typeof(e))) end
function battery(C)
    d = Dict{String,String}(); xs = [Base.invokelatest(C, v) for v in VALS]
    for (v, x) in zip(VALS, xs)
        for f in UN; d["$f($v)"] = ask(f, x); end
        for (w, y) in zip(VALS, xs), f in BI; d["$f($v, $w)"] = ask(f, x, y); end
        for n in NS, f in BI
            f === hypot && continue
            d["$f($v, n=$n)"] = ask(f, x, n); d["$f(n=$n, $v)"] = ask(f, n, x)
        end
        for n in (0, 1, 2, 3, -1, -2, typemin(Int)); d["$v ^ $n"] = ask(^, x, n); end
    end
    for f in (one, eps, typemax); d["$f(T)"] = ask(f, typeof(xs[1])); end
    d
end
TraitWorld.report_pirates!(false); pick = isempty(ARGS) ? eachindex(SHAPES) : parse.(Int, ARGS)
for k in pick
    s, p, fam = SHAPES[k]; M = getglobal(Main, define(k, s, p, fam)); S = Base.invokelatest(getglobal, M, :S); C = fam ? S{Float64} : S
    fs = (UN..., BI..., ^, one, eps, typemax)
    before = battery(C); was = Set(m for f in unique(fs) for m in Base.invokelatest(methods, f))
    err = try Core.eval(M, fam ? :(@implement FloatLike S{V} where {V <: AbstractFloat}) : :(@implement FloatLike S)); "" catch e; first(sprint(showerror, e), 700) end
    new = [m for f in unique(fs) for m in Base.invokelatest(methods, f) if !(m in was)]
    after = battery(C)
    sg(m) = string(m.name, "(", join((x -> x isa Type && x <: Type ? "T" : x === Int ? "Int" : "S").(Base.unwrap_unionall(m.sig).parameters[2:end]), ","), ")")
    println("\nSHAPE $k <: $s, promotion with Int: $p, ", fam ? "family" : "one type", isempty(err) ? "" : "   REFUSED $err")
    println("WRITTEN $k\t", length(new), "\t", join(sort(sg.(new)), " "))
    ch = sort([key for key in keys(after) if after[key] != before[key]]); val = filter(key -> !startswith(before[key], "raises"), ch); now = filter(key -> startswith(after[key], "raises"), after |> keys |> collect)
    println("  raised, now a value: ", length(ch) - length(val), "; still raises: ", length(now), "  e.g. ", join(first(sort(now), 6), "; "))
    println("  CHANGED VALUES: ", length(val))
    g = Dict{String,Vector{String}}(); for key in val; push!(get!(g, String(match(r"^[^(]+(?=\()|\^", key).match) * (occursin("n=", key) ? " beside Int" : ""), String[]), key); end
    for (f, ks) in sort(collect(g)); println("    ", f, " (", length(ks), "): ", join(["$q: $(before[q]) -> $(after[q])" for q in first(ks, 4)], ";  ")); end
end
