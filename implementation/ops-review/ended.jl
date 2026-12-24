# (../ops/ended.jl, its plain session widened: each operation of the list called at `Number`, `Real` and `AbstractFloat`)
# ended.jl <package…> : GT-37's measure. A plain session loads number and table packages and runs them, at concrete and at abstract types; then each named package is loaded,
# and the cached instances it ends are counted, with the methods whose insertion ended them.   PLAIN="A B": other plain packages.
using Random, LinearAlgebra, Statistics
const PLAIN = filter(p -> Base.identify_package(string(p)) !== nothing, Symbol.(split(get(ENV, "PLAIN", "Distributions StaticArrays Unitful IntervalArithmetic StatsBase ForwardDiff Interpolations OffsetArrays FixedPointNumbers CSV DataFrames"))))
t0 = time(); for p in PLAIN; Core.eval(Main, :(import $p)); end; println("PLAIN\t", join(PLAIN, " "), " in ", round(time() - t0; digits = 1), " s")
have(p) = p in PLAIN
function work()
    xs = Any[1, 2.5, 3//2, 1.5f0, big(2), 0x03, 2 + 1im, true]                 # numbers known as `Any` and as `Number`
    s = 0; for x in xs, y in xs; s += x * y + x - y; x == y; oftype(x, y isa Integer && !(y isa Bool) ? 1 : 1); end
    ys = Real[1, 2.5, 3//2, 1.5f0, 0x03]; for x in ys, y in ys; max(x, y); min(x, y); x < y; x <= y; isless(x, y); x / y; clamp(x, 0, 2); end
    for x in ys; -x; abs(x); sign(x); iszero(x); isfinite(x); isinf(x); isnan(x); inv(x); exp(x); log(x); sin(x); hypot(x, x); x^2; sqrt(x); float(x); end
    zs = AbstractFloat[1.0, 2f0, big(3.0)]; for x in zs, y in zs; x + y; x / 2; 2x; 1 - x; x < 1; muladd(x, y, x); end
    sum(ys); sort(ys); extrema(ys); string(ys, xs); A = rand(4, 4); A * A; A \ ones(4); eigen(Symmetric(A + A')); norm(ys)
    if have(:ForwardDiff); F = getglobal(Main, :ForwardDiff); Base.invokelatest(F.gradient, x -> sum(exp.(x) ./ (1 .+ x .^ 2)), [1.0, 2.0, 3.0]); Base.invokelatest(F.hessian, x -> prod(x) + log(x[1]), [1.0, 2.0]); end
    if have(:Unitful); U = getglobal(Main, :Unitful); m = Base.invokelatest(getglobal, U, :m); Base.invokelatest((m) -> string((2.0m + 3m) / 2, sqrt(4.0m * m), 3m < 4m), m); end
    if have(:StaticArrays); S = getglobal(Main, :StaticArrays); Base.invokelatest(() -> (v = S.SVector(1.0, 2.0, 3.0); string(v * 2 + v / 3, norm(v)))); end
    if have(:IntervalArithmetic); I = getglobal(Main, :IntervalArithmetic); Base.invokelatest(() -> (a = I.interval(1.0, 2.0); string(exp(a) + a * a - a / a))); end
    if have(:Distributions); D = getglobal(Main, :Distributions); Base.invokelatest(() -> (d = D.Normal(1.0, 2.0); D.pdf(d, 0.5) + D.cdf(D.Gamma(2.0), 1.0) + D.quantile(d, 0.3) + mean(rand(d, 10)))); end
    if have(:DataFrames); F = getglobal(Main, :DataFrames); Base.invokelatest(() -> (d = F.DataFrame(a = [1, 2, 2], b = [1.5, 2.5, 3.5]); string(F.combine(F.groupby(d, :a), :b => sum), F.describe(d), sort(d, :b)))); end
    if have(:CSV); C, F = getglobal(Main, :CSV), getglobal(Main, :DataFrames); f = joinpath(@__DIR__, "../../interfaces/App/data/sample.csv")      # FT-6's session
        Base.invokelatest(() -> (df = C.read(f, F.DataFrame); d = F.describe(df); c = names(df)[1]; s = sort(df, c); F.combine(F.groupby(df, names(df)[end]), c => sum); nothing)); end
    if have(:FixedPointNumbers); F = getglobal(Main, :FixedPointNumbers); Base.invokelatest(() -> (a = F.N0f8(0.5); string(a + a, a * 0.3, float(a)))); end
end
Base.invokelatest(work)
# each operation of the list by a plain function of its own, at an abstract element type
const OPS1 = (-, one, iszero, isfinite, isinf, inv, float, sign, abs2, abs); const OPS2 = (+, -, *, /, <, <=, max, min, hypot); const OPST = (one, eps, typemax)
for (k, f) in enumerate(OPS1); @eval $(Symbol(:u, k))(xs) = (r = 0; for x in xs; $f(x); r += 1; end; r); end
for (k, f) in enumerate(OPS2); @eval $(Symbol(:b, k))(xs) = (r = 0; for x in xs; $f(x, x); $f(x, 1); $f(2, x); r += 1; end; r); end
for (k, f) in enumerate(OPST); @eval $(Symbol(:t, k))(xs) = (r = 0; for x in xs; $f(typeof(x)); r += 1; end; r); @eval $(Symbol(:tt, k))(Ts::Vector) = [$f(T) for T in Ts]; end
p1(xs) = [x^2 for x in xs]; p2(xs, n) = [x^n for x in xs]
for xs in (Number[1.0, 2f0], Real[1.0, 2f0], AbstractFloat[1.0, 2f0], Any[1.0, 2f0]), f in vcat([Symbol(:u, k) for k in 1:length(OPS1)], [Symbol(:b, k) for k in 1:length(OPS2)], [Symbol(:t, k) for k in 1:length(OPST)], [:p1]); Base.invokelatest(getglobal(@__MODULE__, f), xs); end
for Ts in (Type{<:Real}[Float64, Float32], Type{<:AbstractFloat}[Float64, Float32], Type{<:Number}[Float64]), k in 1:length(OPST); Base.invokelatest(getglobal(@__MODULE__, Symbol(:tt, k)), Ts); end
Base.invokelatest(p2, Real[1.0, 2f0], 3)
function instances()
    out = Core.CodeInstance[]
    Base.visit(Core.methodtable) do m
        m isa Method || return
        for mi in Base.specializations(m)
            mi isa Core.MethodInstance && isdefined(mi, :cache) || continue
            ci = mi.cache
            while true
                ci.owner === nothing && ci.max_world == typemax(UInt) && push!(out, ci)
                isdefined(ci, :next) || break
                ci = ci.next
            end
        end
    end
    return out
end
for p in Symbol.(ARGS)
    was = instances(); mods = Set(keys(Base.loaded_modules))
    log = ccall(:jl_debug_method_invalidation, Any, (Cint,), 1); t = time()
    Core.eval(Main, :(import $p)); t = time() - t
    ccall(:jl_debug_method_invalidation, Any, (Cint,), 0); log = copy(log)
    ended = [ci for ci in was if ci.max_world != typemax(UInt)]
    println("LOAD\t", p, "\t", round(t; digits = 2), " s, ", length(setdiff(keys(Base.loaded_modules), mods)), " modules\tended ", length(ended), " of ", length(was), " instances")
    d = Dict{String,Int}(); for ci in ended; m = Base.Compiler.get_ci_mi(ci).def; k = m isa Method ? string(Base.moduleroot(m.module), ".", m.name) : "toplevel"; m isa Method && m.module === Main && println("   MINE\t", m.name, " ", Base.Compiler.get_ci_mi(ci).specTypes); d[k] = get(d, k, 0) + 1; end
    isempty(d) || println("   OF\t", join(["$k $n" for (k, n) in first(sort(collect(d); by = last, rev = true), 14)], ", "))
    haskey(ENV, "RAW") && for x in log; println("RAW\t", first(replace(string(x isa Core.CodeInstance ? Base.Compiler.get_ci_mi(x) : x), r"\s+" => " "), 200)); end
    causes = Dict{String,Int}(); pending = 0
    for (k, x) in enumerate(log)
        if x isa Core.MethodInstance || x isa Core.CodeInstance; pending += 1
        elseif x isa String && x == "jl_method_table_insert" && k > 1 && log[k-1] isa Method
            m = log[k-1]; c = string(m.name, " ", m.sig); causes[c] = get(causes, c, 0) + pending; pending = 0
        elseif x isa String && pending > 0; c = string(x); causes[c] = get(causes, c, 0) + pending; pending = 0
        end
    end
    for (c, n) in first(sort(collect(causes); by = last, rev = true), 12); println("   BY\t", n, "\t", first(c, 230)); end
end
