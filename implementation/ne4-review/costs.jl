# The review of ne4, questions 4 and 6, in one process (the engine compiled in):
#   A. the library's load: the instances Julia ends (by the function of the method inserted), and the first native
#      inference from the latest world after it (as E-659's worlds.jl);
#   B. ODECore's check: what each run makes afresh (frames noted, fresh stand-ins, Julia's lookups kept, Julia's results
#      kept) and its time and compile time: the first run; after reset!() (cores.jl's "warm"); in a later world without
#      reset!(); again in that world (the verdict cache);
#   C. FunctionVectorEventCallback's inner call: the arms ne4 builds (by substitution) and the arms ne3's narrowed_spec
#      built (the intersection's shape), for each method under the bound.
#     julia --project=env-odecore costs.jl
const CC = Base.Compiler
inv = ccall(:jl_debug_method_invalidation, Any, (Cint,), 1)
t0 = time(); using TraitWorld; tload = time() - t0
ccall(:jl_debug_method_invalidation, Any, (Cint,), 0)
const TW = TraitWorld
const B = TW.Bounds
println("costs.jl: julia ", Base.GIT_VERSION_INFO.commit_short, ", TraitWorld ", readchomp(`git -C $(pkgdir(TraitWorld)) rev-parse --short HEAD`),
        ", engine compiled in ", isdefined(TW, :Bounds), "; load ", round(tload; digits = 2), " s")
# A. the instances ended at the load, by the function whose method was inserted
let causes = Dict{String,Int}(), ccs = Dict{String,Int}(), pending = Any[], n = 0, ncc = 0
    i = 1
    while i <= length(inv)
        x = inv[i]
        if x isa Core.MethodInstance
            push!(pending, x); i += 1; i <= length(inv) && inv[i] isa Integer && (i += 1)
        elseif i < length(inv) && inv[i + 1] isa String
            k = x isa Method ? string(x.name) : string(typeof(x))
            causes[k] = get(causes, k, 0) + length(pending)
            c = count(mi -> mi.def isa Method && parentmodule(mi.def) === Base.Compiler, pending)
            ccs[k] = get(ccs, k, 0) + c; n += length(pending); ncc += c
            empty!(pending); i += 2
        else
            i += 1
        end
    end
    println("A. the library's load ends ", n, " instances, ", ncc, " of Base.Compiler; by the function of the method inserted (Base.Compiler's instances):")
    for (k, v) in sort(collect(causes); by = x -> -x[2])[1:min(25, end)]
        println("    ", lpad(v, 6), " (", lpad(ccs[k], 6), ")  ", k)
    end
end
@eval f_probe(x) = x + 1
mi = Base.invokelatest(() -> CC.specialize_method(only(methods(f_probe)), Tuple{typeof(f_probe), Int}, Core.svec()))
Base.cumulative_compile_timing(true)
c0 = Base.cumulative_compile_time_ns()
t = @elapsed Base.invokelatest(CC.typeinf_ext, CC.NativeInterpreter(), mi, CC.SOURCE_MODE_NOT_REQUIRED)
c1 = Base.cumulative_compile_time_ns()
println("A. the first native inference from the latest world: ", round(t; digits = 3), " s, of which compiling ", round((c1[1] - c0[1]) / 1e9; digits = 3), " s")

# B. ODECore's check
@eval using ODECore
M = getglobal(Main, :ODECore)
nlookups() = sum(length, values(B.LOOKUPS); init = 0)
function run(label)
    w = Base.get_world_counter()
    s0 = TW._NEXT_STANDIN[]; l0 = nlookups(); j0 = length(B.JRT)
    c0 = Base.cumulative_compile_time_ns()
    t = @elapsed (r = Base.invokelatest(check_bounds, M))
    c1 = Base.cumulative_compile_time_ns()
    C = B.cache_of(w)
    n = Dict(:pass => 0, :refused => 0, :notyet => 0); for v in r.verdicts; n[v.verdict] += 1; end
    println("B. ", rpad(label, 34), ": ", round(t; digits = 2), " s (compiling ", round((c1[1] - c0[1]) / 1e9; digits = 2), " s); frames noted in the world's tables ",
            length(C.notes), "; fresh stand-ins made ", TW._NEXT_STANDIN[] - s0, " (registered in the world: ", length(C.bound), "); Julia's lookups kept +", nlookups() - l0,
            " (all ", nlookups(), "); Julia's results kept +", length(B.JRT) - j0, "; arms ", length(C.narrowed), "; verdicts ", n)
end
run("first")
run("again, same world")
B.reset!(); run("after reset!() (cores.jl's warm)")
@eval f_newworld() = 1
run("a later world, no reset!()")
run("again, same world")

# C. FunctionVectorEventCallback's inner call: ne4's arms against ne3's
function ne3_narrowed_spec(st, gen, vars, m::Method)
    ti = typeintersect(gen, m.sig)
    ti === Union{} && return nothing, "(no intersection)"
    back = Dict{Symbol,Any}(v.name => S for (S, v) in vars)
    subst = Pair{TypeVar,Any}[]
    while ti isa UnionAll
        v = ti.var
        S = get(back, v.name, nothing)
        val = if S !== nothing && (v.ub === st.bound[S] || v.ub === Any)
            S
        elseif isconcretetype(v.ub)
            v.ub
        elseif v.ub isa DataType && isabstracttype(v.ub) && !Base.has_free_typevars(v.ub) && v.ub !== Any
            Symbol("fresh stand-in under ", v.ub)
        else
            nothing
        end
        val === nothing && return nothing, string("narrowing to ", v.ub)
        val isa Symbol && return nothing, string(val)
        push!(subst, v => val)
        ti = ti.body
    end
    out = ti
    for (v, val) in subst
        out = try (UnionAll(v, out)){val} catch; return nothing, "narrowing" end
    end
    return out, ""
end
for m in TW.package_entries(M)
    m.name === :FunctionVectorEventCallback || continue
    cs = TW._served_check_signature(m, TW.check_signature(m)); sig = cs.sig
    u = Base.unwrap_unionall(sig)
    length(u.parameters) == 5 || continue
    T1 = u.parameters[1].parameters[1]
    Base.unwrap_unionall(T1).name.wrapper === getglobal(M, :FunctionVectorEventCallback) || continue
    ps = Base.unwrap_unionall(T1).parameters
    length(ps) >= 3 && ps[1] isa DataType && TW.is_standin(ps[1]) || continue
    w = Base.get_world_counter(); Cw = B.cache_of(w)
    st = B.State(TW._package_root(M), w, Cw.bound, IdDict{Any,Bool}(), Cw.gmemo, Cw.notes, Cw, nothing)
    B.register!(st, cs.vars); B.register_all!(st, sig)
    S1, S2, S3 = ps[1], ps[2], ps[3]
    DC, DA, DI = u.parameters[2], u.parameters[3], u.parameters[5]
    W = getglobal(M, :FunctionVectorEventCallback){S1, S2, S3, DC, DA, DI}
    inner = Tuple{Type{W}, DC, DA, Int, DI}
    println("C. the entry ", m.sig, "\n   its check signature ", sig, "\n   the inner call ", inner)
    gen, vars, G = B.under_bound(st, inner)
    println("   the generalization ", gen)
    for mm in B.matches(G)
        mt = mm.method
        println("   method ", mt.sig, " (covers ", mm.fully_covers, "); gen <: its signature: ", gen <: mt.sig)
        s4, why4 = gen <: mt.sig ? (inner, "") : B.narrowed_spec(st, inner, mt)
        println("     ne4's arm: ", s4 === nothing ? string("none: ", why4) : s4)
        s3, why3 = ne3_narrowed_spec(st, gen, vars, mt)
        println("     ne3's arm: ", s3 === nothing ? string("none: ", why3) : s3)
        println("     typeintersect(gen, sig): ", typeintersect(gen, mt.sig))
    end
end
