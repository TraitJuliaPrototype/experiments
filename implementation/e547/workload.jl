# E-547: a fixed workload of fresh functions and fresh types, without packages.
# A batch defines N new parametric structs, each with `+` and `zero`, and two new functions per index
# that call Base on them (comprehension, reduce, map, filter, Dict, sort!, string). Every call of a
# batch is a first call, so its time is mostly inference, optimization and code generation.
# Batches: `warm` (not reported apart: it compiles what the later batches share, and under
# JULIA_COMPILER_BY_FACTS=1 the compiler itself), then `b1` and `b2`, each timed.
# Prints per batch: wall time, compile time (Base.cumulative_compile_time_ns), a digest of the results.
# With E547_G2=1 it also counts the CodeInstances b1 makes, by policy and whether deep G2 (compiler §3.2).
# Usage: julia --startup-file=no workload.jl            (E547_N, default 40)
const N = parse(Int, get(ENV, "E547_N", "40"))
const G2BIT, FACTSBIT = 0x10, 0x20

function batch_exprs(tag)
    ex = Expr(:block)
    for i in 1:N
        S = Symbol("S_", tag, "_", i); f = Symbol("f_", tag, "_", i); g = Symbol("g_", tag, "_", i)
        push!(ex.args, quote
            struct $S{T}
                x::T
                y::Float64
            end
            Base.:+(a::$S, b::$S) = $S(a.x + b.x, a.y + b.y)
            Base.zero(::Type{$S{T}}) where {T} = $S(zero(T), 0.0)
            function $f(v::Vector{Float64}, k::Int)
                s = sum(abs2, v) + k
                d = Dict{Int,Float64}()
                for (j, y) in enumerate(v)
                    d[j] = y * s + $i
                end
                t = sort!(collect(values(d)))
                return string("r", $i, ":", round(t[end]; digits = 2))
            end
            function $g(n::Int)
                xs = [$S(j, Float64(j) / $i) for j in 1:n]
                tot = reduce(+, xs; init = zero($S{Int}))
                ys = map(z -> z.y * 2, xs)
                m = maximum(ys)
                return (tot.x, round(tot.y + m; digits = 3), length(filter(>(1.0), ys)))
            end
        end)
    end
    return ex
end

function native_cis()
    s = IdSet{Any}()
    Base.visit(Core.methodtable) do m
        for mi in Base.specializations(m)
            ci = isdefined(mi, :cache) ? mi.cache : nothing
            while ci !== nothing
                ci.owner === nothing && push!(s, ci)
                ci = isdefined(ci, :next) ? ci.next : nothing
            end
        end
    end
    return s
end

function run_batch(tag)
    Core.eval(Main, batch_exprs(tag))
    return Base.invokelatest(time_batch, tag)
end

function time_batch(tag)
    v = [sin(0.1j) for j in 1:50]
    fs = [getfield(Main, Symbol("f_", tag, "_", i)) for i in 1:N]
    gs = [getfield(Main, Symbol("g_", tag, "_", i)) for i in 1:N]
    Base.cumulative_compile_timing(true)
    c0 = Base.cumulative_compile_time_ns()
    t0 = time_ns()
    h = UInt(0)
    for i in 1:N
        h = hash(Base.invokelatest(fs[i], v, i), h)
        h = hash(Base.invokelatest(gs[i], 20), h)
    end
    t1 = time_ns()
    c1 = Base.cumulative_compile_time_ns()
    Base.cumulative_compile_timing(false)
    return (t1 - t0) / 1e6, (c1[1] - c0[1]) / 1e6, h
end

# the runtime's switches; vanilla has neither
has(sym) = Base.Libc.Libdl.dlsym(Base.Libc.Libdl.dlopen(Base.Libc.Libdl.dlpath("libjulia-internal")), sym; throw_error = false) !== nothing
setting = has(:jl_compile_by_facts_all) ? (ccall(:jl_compile_by_facts_all, Cint, ()) != 0 ? "all" : "product") : "vanilla"
cbf = has(:jl_compiler_by_facts) && ccall(:jl_compiler_by_facts, Cint, ()) != 0
println("e547 workload: ", Base.GIT_VERSION_INFO.commit_short, " setting ", setting,
        cbf ? ", compiler by facts" : "", ", image ", basename(unsafe_string(Base.JLOptions().image_file)), ", N ", N)
tw = @elapsed (w = run_batch("warm"))
println("warm: ", round(tw; digits = 2), " s (calls ", round(w[1]; digits = 1), " ms, compile ", round(w[2]; digits = 1), " ms)")
before = get(ENV, "E547_G2", "0") == "1" ? native_cis() : nothing
# E-548: with the dispatch profiler on, count the timed batches only
get(ENV, "JULIA_DISPATCH_PROFILE", "0") == "1" && ccall(:jl_dispatch_profile_reset, Cvoid, ())
for tag in ("b1", "b2")
    t, c, h = run_batch(tag)
    println(tag, ": ", round(t; digits = 1), " ms, compile ", round(c; digits = 1), " ms, digest ", string(h % UInt32; base = 16))
    if tag == "b1" && before !== nothing
        after = native_cis()
        cnt = Dict{Symbol,Int}(:plain => 0, :plain_g2 => 0, :facts => 0, :facts_g2 => 0)
        for ci in after
            ci in before && continue
            k = (ci.flags & FACTSBIT) != 0 ? :facts : :plain
            cnt[k] += 1
            (ci.flags & G2BIT) != 0 && (cnt[Symbol(k, :_g2)] += 1)
        end
        for k in (:plain, :facts)
            nk = cnt[k]
            gk = cnt[Symbol(k, :_g2)]
            println("  b1 made ", k, ": ", nk, " CodeInstances, deep G2 ", gk, " (", nk == 0 ? "-" : string(round(100gk / nk; digits = 1)), " %)")
        end
    end
end
