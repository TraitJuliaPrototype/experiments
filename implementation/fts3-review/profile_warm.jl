# The review of FT-S3: E-581's profile.jl with a warm-up run. E-581 / E-582 (W-192 item (2b), FT-S3): where a package check spends its time, by the owner of each inferred frame.
#     julia --startup-file=no --project=<env> profile.jl <package> <module> <label>
# The check is `check_fully_typed(M; own = true)` in a session, as the FT-S1 review's `profile_odecore.jl`:
#   1. a sampling profile at 5 ms, only the samples inside the check, each put to a phase: the closed check (its
#      inference and optimizer, its verifier, the boundary hook), the walk (rule 7's tests), the rest (bookkeeping);
#   2. each code instance the closed check made, read before `closed_drop!` ends it: its recorded inference self-time
#      (inference and optimization of that frame, not its callees) put to the owner of its method;
#   3. each instance the walk reads (`_walk_instance`, memoized per package check), timed, put to its method's owner;
#   4. Base's time by the function of Base the module's (or the library's, or another package's) code called into:
#      the edges of the closed check's code, each Base frame put to the first Base frame on a path from outside Base.
# Script-only instrumentation: `closed_drop!` redefined with the same body and a record first; a more specific method of
# `_walk_instance` that times the original by `invoke`. Nothing in the trees is changed.
pkg, modname, label = ARGS[1], ARGS[2], ARGS[3]
using Profile, TraitWorld
@eval using $(Symbol(pkg))
const M = getfield(@__MODULE__, Symbol(pkg)) isa Module && Symbol(pkg) == Symbol(modname) ?
    getfield(@__MODULE__, Symbol(pkg)) : getfield(getfield(@__MODULE__, Symbol(pkg)), Symbol(modname))
const TW = TraitWorld
const CC = TW.CC
println("E-581 profile ", label, ": julia ", Base.GIT_VERSION_INFO.commit_short, ", TraitWorld ",
        readchomp(`git -C $(pkgdir(TraitWorld)) rev-parse --short HEAD`), " (", pkgdir(TraitWorld), "); module ", M,
        "; node ", gethostname(), "; load ", strip(read("/proc/loadavg", String)), "; threads ", Threads.nthreads())

# --- the owner of a method -------------------------------------------------------------------------------------------
const STDLIB_DIR = normpath(Sys.STDLIB)
const LIBRARY = Set{Module}([TW, TW.BaseTraits])
function owner(m::Module)
    r = Base.moduleroot(m)
    (r === Base || r === Core || r === CC || r === Core.Compiler || string(nameof(r)) == "Compiler") && return "Base and Core"
    (r === Base.moduleroot(M) || r === M) && return "the module ($(nameof(M)))"
    (r in LIBRARY || Base.moduleroot(r) === TW) && return "the library (TraitWorld, BaseTraits)"
    p = pathof(r)
    p !== nothing && startswith(normpath(p), STDLIB_DIR) && return "standard libraries"
    p === nothing && isdefined(Base, :STDLIBS_BY_VERSION) && return "standard libraries"
    return "other packages"
end
owner(mi::Core.MethodInstance) = mi.def isa Method ? owner((mi.def::Method).module) : owner(mi.def::Module)
pkgname(mi::Core.MethodInstance) = string(nameof(Base.moduleroot(mi.def isa Method ? (mi.def::Method).module : mi.def::Module)))
fname(mi::Core.MethodInstance) = mi.def isa Method ? string(parentmodule((mi.def::Method).module) === Base ? "" : "", (mi.def::Method).module, ".", (mi.def::Method).name) : string(mi.def)

# --- 2. the closed check's code instances, read before they are dropped ------------------------------------------------
const REC = Any[]      # (level, [(mi, self seconds, callee mis)])
isbody(n) = startswith(string(n), "#_check_methods#")
function _record_codes(codes)
    lvl = count(f -> isbody(f.func), stacktrace())
    v = Any[]
    for ci in codes
        ci isa Core.CodeInstance || continue
        mi = CC.get_ci_mi(ci)
        t = Float64(reinterpret(Float16, ci.time_infer_self))
        es = isdefined(ci, :edges) ? ci.edges : Core.svec()
        cs = Core.MethodInstance[]
        for e in es
            e isa Core.CodeInstance && (e = CC.get_ci_mi(e))
            e isa Core.MethodInstance && push!(cs, e)
        end
        push!(v, (mi, t, cs))
    end
    push!(REC, (lvl, v))
    return nothing
end
Core.eval(CC, quote
    function closed_drop!(owner::ClosedCheck, world::UInt)
        Core.Main._record_codes(owner.codes)
        for ci in owner.codes
            ci = ci::CodeInstance
            closed_end_code!(ci, world)
            closed_unlink_code!(ci)
        end
        empty!(owner.codes)
        return nothing
    end
end)

# --- 3. the walk's instances, timed ------------------------------------------------------------------------------------
const WALK = Any[]     # (T, mfix, seconds)
function TW._walk_instance(@nospecialize(T), mfix::Union{Nothing,Core.MethodMatch,Method}, root::Module,
                           rd::TW._WalkReadings, world::UInt)
    t = time_ns()
    r = invoke(TW._walk_instance, Tuple{Any,Any,Module,TW._WalkReadings,UInt}, T, mfix, root, rd, world)
    push!(WALK, (T, mfix, (time_ns() - t) * 1e-9))
    return r
end
const HOOK = Dict{Any,Float64}()   # the frame's instance => seconds in the boundary hook (run inside its inference)
for fn in (:_boundary!, :_boundary_abstract!)
    @eval function TW.$fn(st::TW._BoundaryState, interp::CC.NativeInterpreter, @nospecialize(f), argtypes::Vector{Any}, sv)
        t = time_ns()
        invoke(TW.$fn, Tuple{TW._BoundaryState,Any,Any,Vector{Any},Any}, st, interp, f, argtypes, sv)
        k = sv isa CC.InferenceState ? sv.linfo : nothing
        HOOK[k] = get(HOOK, k, 0.0) + (time_ns() - t) * 1e-9
        return nothing
    end
end
function walk_method(T, mfix)
    mfix isa Method && return mfix
    mfix isa Core.MethodMatch && return mfix.method
    ms = try Base._methods_by_ftype(T, 1, Base.get_world_counter()) catch; nothing end
    (ms isa Vector && length(ms) == 1) ? (ms[1]::Core.MethodMatch).method : nothing
end

# --- 1. the profile --------------------------------------------------------------------------------------------------
Profile.init(n = 30_000_000, delay = 0.005)
t0 = time()
# (the review of FT-S3: the check run once before the profile, so that the library's own code, and the script's
# redefinitions of `_walk_instance`, `_boundary!` and `closed_drop!` that invalidate its callers, are compiled)
t_warm = @elapsed TW.check_fully_typed(M; own = true)
println("warm-up run (cold, the profile.jl setting): ", round(t_warm; digits = 1), " s")
empty!(REC); empty!(WALK); empty!(HOOK)
r = Profile.@profile TW.check_fully_typed(M; own = true)
tcheck = time() - t0
nent = length(r.methods)
nnar = sum(c -> length(c.narrowed), r.methods; init = 0)
nnot = count(c -> !isempty(c.faults), r.methods)
println("check: ", round(tcheck; digits = 1), " s; entries ", nent, "; narrowed lines ", nnar, "; entries with a fault ", nnot,
        "; closed checks ", length(REC), "; walked instances ", length(WALK))
data = Profile.fetch(include_meta = false)
names = Dict{UInt64,Vector{Symbol}}()
fnames(ip) = get!(() -> [Symbol(sf.func) for sf in Profile.lookup(ip)], names, ip)
const OPT = Set([:optimize, :run_passes_ipo_safe, :optimize_passes, :optimize_finish!, :ssa_inlining_pass!, :sroa_pass!,
                 :adce_pass!, :compact!, :construct_ssa!, :slot2reg, :convert_to_ircode, :ipo_dataflow_analysis!])
# each sample to its innermost phase: the boundary hook, the verifier, a walked instance, the closed check (inference and
# optimizer), the walk's own driver (narrowing, check signatures), or the bookkeeping around them
function classify(fs)
    sub = "other"
    for n in fs     # leaf first
        s = string(n)
        if sub == "other"
            n in OPT && (sub = "optimizer")
            sub == "other" && (startswith(s, "typeinf") || startswith(s, "abstract_") || n in (:doworkloop, :finishinfer!,
                :finish_nocycle, :finish_cycle, :const_prop_call)) && (sub = "inference")
        end
        (s == "_boundary!" || s == "_boundary_abstract!") && return ("boundary hook", "")
        (occursin("verify", s) && !occursin("verify_create_stackframes", s)) && return ("verifier", "")
        s == "_walk_instance" && return ("walk: instances", sub)
        s == "closed_check" && return ("closed check", sub)
        (s == "_walk_and_narrow!" || startswith(s, "#_walk_and_narrow!") || s == "_walk_tests" || startswith(s, "#_walk_tests")) &&
            return ("walk: driver", sub)
    end
    return ("bookkeeping", sub)
end
inside = 0; tab = Dict{Tuple{String,String},Int}(); bylvl = Dict{Int,Int}()
inner = Dict{Tuple{String,String},Int}()     # bookkeeping and the walk's driver: the innermost TraitWorld function
sample = UInt64[]
const TWFILES = Set(readdir(joinpath(pkgdir(TraitWorld), "src")))
function account!(s)
    isempty(s) && return
    fs = Symbol[]; fl = String[]
    for ip in s
        for sf in Profile.lookup(ip); push!(fs, Symbol(sf.func)); push!(fl, basename(string(sf.file))); end
    end
    any(n -> occursin("check_fully_typed", string(n)), fs) || return
    global inside += 1
    k = classify(fs)
    tab[k] = get(tab, k, 0) + 1
    d = count(isbody, fs); bylvl[d] = get(bylvl, d, 0) + 1
    if k[1] in ("bookkeeping", "walk: driver")
        i = findfirst(f -> f in TWFILES, fl)
        q = (k[1], i === nothing ? "?" : string(fs[i], " (", fl[i], ")"))
        inner[q] = get(inner, q, 0) + 1
    end
end
for x in data
    x == 0 ? (account!(sample); empty!(sample)) : push!(sample, x)
end
account!(sample)
pc(n, d) = string(round(100 * n / max(d, 1e-9); digits = 1), " %")
println("\n## 1. samples inside the check: ", inside, " (0.005 s each: ", round(inside * 0.005; digits = 1), " s), each at its innermost phase")
phase(p) = sum((n for ((a, b), n) in tab if a == p); init = 0)
for top in ("closed check", "walk: instances", "walk: driver", "boundary hook", "verifier", "bookkeeping")
    tot = phase(top)
    println("  ", rpad(top, 16), lpad(tot, 7), "  ", lpad(pc(tot, inside), 7), "   ",
            join([string(b, " ", pc(n, inside)) for ((a, b), n) in sort(collect(tab); by = x -> -x[2]) if a == top && b != ""], "; "))
end
println("  by the level of narrowing: ", join([string(d, ": ", pc(bylvl[d], inside)) for d in sort(collect(keys(bylvl)))], "; "))
println("  in the walk's driver and the bookkeeping, the innermost function of the library, the first 15:")
for ((a, b), n) in first(sort(collect(inner); by = x -> -x[2]), 15)
    println("    ", rpad(a, 14), rpad(b, 60), pc(n, inside))
end

# --- 2'. the closed check's inference by owner -------------------------------------------------------------------------
function table(title, rows, total; unit = "s")
    println(title)
    for (k, (t, n)) in sort(collect(rows); by = x -> -x[2][1])
        println("  ", rpad(k, 40), lpad(round(t; digits = 2), 9), " ", unit, "  ", lpad(pc(t, total), 7), "   ", n, " instances")
    end
end
inf = Dict{String,Tuple{Float64,Int}}(); inflvl = Dict{Int,Dict{String,Float64}}()
pk = Dict{String,Tuple{Float64,Int}}()
for (lvl, v) in REC, (mi, t0, _) in v
    o = owner(mi)
    t = max(t0 - get(HOOK, mi, 0.0), 0.0)
    a = get(inf, o, (0.0, 0)); inf[o] = (a[1] + t, a[2] + 1)
    d = get!(() -> Dict{String,Float64}(), inflvl, lvl); d[o] = get(d, o, 0.0) + t
    if o == "other packages" || o == "standard libraries" || o == "the library (TraitWorld, BaseTraits)"
        q = pkgname(mi); a = get(pk, q, (0.0, 0)); pk[q] = (a[1] + t, a[2] + 1)
    end
end
Sinf = sum(x -> x[1], values(inf); init = 0.0)
ninf = sum(x -> x[2], values(inf); init = 0)
samp_ci = phase("closed check") * 0.005
println("\n## 2. the closed check's code instances by the owner of their method (recorded self-time: inference and optimization)")
println("  recorded (less the boundary hook run in each frame, ", round(sum(values(HOOK); init = 0.0); digits = 1), " s timed): ", round(Sinf; digits = 1),
        " s over ", ninf, " code instances; the closed check sampled (its inference and optimizer): ", round(samp_ci; digits = 1),
        " s. The recorded times are wall time and include constant propagation's frames and pauses; only their proportions are used below")
table("  by owner:", inf, Sinf)
for lvl in sort(collect(keys(inflvl)))
    d = inflvl[lvl]; s = sum(values(d))
    println("  level ", lvl, ": ", round(s; digits = 1), " s; ", join([string(k, " ", pc(v, s)) for (k, v) in sort(collect(d); by = x -> -x[2])], "; "))
end
table("  outside Base and the module, by package:", pk, Sinf)

# --- 3'. the walk by owner -------------------------------------------------------------------------------------------
wk = Dict{String,Tuple{Float64,Int}}()
for (T, mfix, t) in WALK
    m = walk_method(T, mfix)
    o = m === nothing ? "(no one method)" : owner(m.module)
    a = get(wk, o, (0.0, 0)); wk[o] = (a[1] + t, a[2] + 1)
end
Swk = sum(x -> x[1], values(wk); init = 0.0)
samp_wk = phase("walk: instances") * 0.005
println("\n## 3. the walk's instances by the owner of their method (timed, each with the readings it makes apart)")
println("  timed: ", round(Swk; digits = 1), " s over ", length(WALK), " instances; the walk sampled: ", round(samp_wk; digits = 1), " s")
table("  by owner:", wk, Swk)

# --- the whole check by owner ----------------------------------------------------------------------------------------
println("\n## 4. the check by owner: the closed check's sampled time split by the recorded proportions, the walked instances' by",
        " their timed proportions; the boundary hook, the verifier, the walk's driver and the bookkeeping are the check's machinery")
tot = Dict{String,Float64}()
for (k, (t, _)) in inf; tot[k] = get(tot, k, 0.0) + samp_ci * t / max(Sinf, 1e-9); end
for (k, (t, _)) in wk; tot[k] = get(tot, k, 0.0) + samp_wk * t / max(Swk, 1e-9); end
for p in ("boundary hook", "verifier", "walk: driver", "bookkeeping")
    tot["the check's machinery: " * p] = phase(p) * 0.005
end
T = inside * 0.005
for (k, t) in sort(collect(tot); by = x -> -x[2])
    println("  ", rpad(k, 50), lpad(round(t; digits = 1), 7), " s  ", lpad(pc(t, T), 7))
end
bs = get(tot, "Base and Core", 0.0) + get(tot, "standard libraries", 0.0)
println("  Base, Core and the standard libraries together: ", pc(bs, T), " of the check (", round(bs; digits = 1), " s of ", round(T; digits = 1), " s)")
println("  the closed check's own inference of Base, Core and the standard libraries: ",
        pc(samp_ci * (get(inf, "Base and Core", (0.0, 0))[1] + get(inf, "standard libraries", (0.0, 0))[1]) / max(Sinf, 1e-9), T))

# --- 4'. Base's time by the function called into from outside Base ------------------------------------------------------
const CALLS = Dict{String,Tuple{Float64,Int}}()
gate = Dict{String,Tuple{Float64,Int}}(); selfb = Dict{String,Tuple{Float64,Int}}()
for (lvl, v) in REC
    own = IdDict{Any,String}(); tm = IdDict{Any,Float64}(); cs = IdDict{Any,Vector{Core.MethodInstance}}()
    for (mi, t, c) in v
        own[mi] = owner(mi); tm[mi] = get(tm, mi, 0.0) + t; cs[mi] = c
    end
    entry = IdDict{Any,String}()
    queue = Any[]
    for (mi, o) in own
        o == "Base and Core" && continue
        for c in get(cs, mi, Core.MethodInstance[])
            get(own, c, "") == "Base and Core" || continue
            haskey(entry, c) && continue
            entry[c] = string(fname(c), "  (from ", o == "the library (TraitWorld, BaseTraits)" ? "the library" : o, ")")
            push!(queue, c)
        end
    end
    while !isempty(queue)
        x = popfirst!(queue)
        for c in get(cs, x, Core.MethodInstance[])
            get(own, c, "") == "Base and Core" || continue
            haskey(entry, c) && continue
            entry[c] = entry[x]; push!(queue, c)
        end
    end
    for (mi, o) in own
        o == "Base and Core" || continue
        g = get(entry, mi, "(reached only from Base's code, or as an entry itself)")
        a = get(gate, g, (0.0, 0)); gate[g] = (a[1] + tm[mi], a[2] + 1)
        f = fname(mi); a = get(selfb, f, (0.0, 0)); selfb[f] = (a[1] + tm[mi], a[2] + 1)
    end
end
Sb = sum(x -> x[1], values(gate); init = 0.0)
println("\n## 5. Base's recorded inference time by the function of Base called into from outside Base (", round(Sb; digits = 1), " s), the first 40:")
for (k, (t, n)) in first(sort(collect(gate); by = x -> -x[2][1]), 40)
    println("  ", rpad(k, 90), lpad(round(t; digits = 2), 8), " s  ", lpad(pc(t, Sb), 7), "  ", n)
end
println("\n## 5b. the calls from outside Base into the five costliest of them: caller, callee's types, Base time below it")
topg = [k for (k, _) in first(sort(collect(gate); by = x -> -x[2][1]), 6) if !startswith(k, "(")][1:min(end, 5)]
for (lvl, v) in REC
    own = IdDict{Any,String}(); tm = IdDict{Any,Float64}(); cs = IdDict{Any,Vector{Core.MethodInstance}}()
    for (mi, t, c) in v; own[mi] = owner(mi); tm[mi] = get(tm, mi, 0.0) + t; cs[mi] = c; end
    for (mi, o) in own
        o == "Base and Core" && continue
        for c in get(cs, mi, Core.MethodInstance[])
            get(own, c, "") == "Base and Core" || continue
            any(g -> startswith(g, fname(c) * "  "), topg) || continue
            # the Base time reachable from this call's callee (each frame once)
            seen = IdSet{Any}(); q = Any[c]; t = 0.0
            while !isempty(q)
                x = pop!(q); x in seen && continue; push!(seen, x)
                get(own, x, "") == "Base and Core" || continue
                t += get(tm, x, 0.0); append!(q, get(cs, x, Core.MethodInstance[]))
            end
            k = string(fname(c), " <- ", fname(mi), " at ", first(string(c.specTypes), 150))
            a = get(CALLS, k, (0.0, 0)); CALLS[k] = (a[1] + t, a[2] + 1)
        end
    end
end
for (k, (t, n)) in first(sort(collect(CALLS); by = x -> -x[2][1]), 25)
    println("  ", rpad(first(k, 240), 240), lpad(round(t; digits = 2), 8), " s  ", n)
end
println("\n## 6. Base's functions by their own recorded inference time, the first 30:")
for (k, (t, n)) in first(sort(collect(selfb); by = x -> -x[2][1]), 30)
    println("  ", rpad(k, 60), lpad(round(t; digits = 2), 8), " s  ", lpad(pc(t, Sb), 7), "  ", n)
end
println("\nload after: ", strip(read("/proc/loadavg", String)))
# the walked instances by method, with their time, for a diff between settings (logs/walkdump-<label>.txt)
let d = Dict{String,Tuple{Int,Float64}}()
    for (T, mfix, t) in WALK
        m = walk_method(T, mfix)
        k = m === nothing ? "(no one method)" : string(m.module, ".", m.name, " @", basename(string(m.file)), ":", m.line)
        a = get(d, k, (0, 0.0)); d[k] = (a[1] + 1, a[2] + t)
    end
    open(joinpath(@__DIR__, "logs", "walkdump-" * label * ".txt"), "w") do io
        for (k, (n, t)) in sort(collect(d); by = x -> -x[2][2]); println(io, n, "\t", round(t; digits = 3), "\t", k); end
    end
end
