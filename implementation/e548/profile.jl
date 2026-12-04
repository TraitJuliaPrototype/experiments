# E-548: a sampling profile, with C and Julia frames, of E-547's workload (batches b1 and b2 after a warm-up).
# Uses the runtime's sampler directly (jl_profile_*), as the Profile library does, so that no package is
# loaded; every address is looked up in this process (StackTraces.lookup: C frames, Julia frames with their
# method instances, inlined frames expanded).
#
# Each sample is classed twice:
#   by its innermost frame ("self"):
#     dispatch     C frames reached from a run-time dispatch entry (jl_apply_generic and its kin, jl_invoke)
#                  before any Julia frame: the lookup, the call cache, the call's own cost
#     alloc        C frames under an allocation entry (jl_gc_small_alloc, jl_box_*, jl_alloc_*)
#     gc           C frames under a collection (jl_gc_collect)
#     typesys      C frames of the type system (subtyping, intersection, method matching, type construction)
#     codegen      C/C++ frames of code generation (jl_emit_*, LLVM)
#     otherC       any other C frame
#     compiler     a Julia frame of the compiler's modules
#     base         a Julia frame of Base or Core
#     workload     a Julia frame of Main
#   by phase (the innermost phase frame on the stack): codegen, optimize, inference, run (none of them).
# For dispatch samples, the caller: the first Julia frame outside the dispatch machinery.
# Writes: <out>.summary (tables), <out>.folded (stacks, Module.function;... count, for flame graphs).
# Usage: julia profile.jl <out>            E547_N (default 40), E548_DELAY_US (default 2000)
const N = parse(Int, get(ENV, "E547_N", "40"))
const OUT = ARGS[1]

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
function calls(tag)
    v = [sin(0.1j) for j in 1:50]
    h = UInt(0)
    for i in 1:N
        h = hash(Base.invokelatest(getfield(Main, Symbol("f_", tag, "_", i)), v, i), h)
        h = hash(Base.invokelatest(getfield(Main, Symbol("g_", tag, "_", i)), 20), h)
    end
    return h
end

has(sym) = Base.Libc.Libdl.dlsym(Base.Libc.Libdl.dlopen(Base.Libc.Libdl.dlpath("libjulia-internal")), sym; throw_error = false) !== nothing
setting = has(:jl_compile_by_facts_all) ? (ccall(:jl_compile_by_facts_all, Cint, ()) != 0 ? "all" : "product") : "vanilla"
cbf = has(:jl_compiler_by_facts) && ccall(:jl_compiler_by_facts, Cint, ()) != 0
header = string("e548 profile: ", Base.GIT_VERSION_INFO.commit_short, " setting ", setting, cbf ? ", compiler by facts" : "",
                ", image ", basename(unsafe_string(Base.JLOptions().image_file)), ", N ", N)
println(header)

Core.eval(Main, batch_exprs("warm")); Base.invokelatest(calls, "warm")
Core.eval(Main, batch_exprs("b1")); Core.eval(Main, batch_exprs("b2"))

delay_ns = UInt64(parse(Int, get(ENV, "E548_DELAY_US", "2000")) * 1000)
ccall(:jl_profile_init, Cint, (Csize_t, UInt64), 100_000_000, delay_ns) == 0 || error("jl_profile_init")
ccall(:jl_profile_clear_data, Cvoid, ())
t0 = time_ns()
ccall(:jl_profile_start_timer, Cint, (UInt8,), 0) >= 0 || error("jl_profile_start_timer")
h1 = Base.invokelatest(calls, "b1"); h2 = Base.invokelatest(calls, "b2")
ccall(:jl_profile_stop_timer, Cvoid, ())
wall = (time_ns() - t0) / 1e6
len = ccall(:jl_profile_len_data, Csize_t, ())
data = copy(unsafe_wrap(Array, ccall(:jl_profile_get_data, Ptr{UInt}, ()), (Int(len),)))
ccall(:jl_profile_is_buffer_full, Cint, ()) != 0 && println("WARNING: the sample buffer is full")

# the samples: each block is ips (innermost first), 4 metadata words, two zeros
samples = Vector{Vector{UInt}}()
let start = 1, i = 1
    while i <= length(data)
        if i >= 6 && data[i] == 0 && data[i-1] == 0 && data[i-2] in 1:3
            push!(samples, data[start:i-6]); start = i + 1
        end
        i += 1
    end
end

const frames_of = Dict{UInt,Vector{Base.StackTraces.StackFrame}}()
lookup(ip) = get!(() -> Base.StackTraces.lookup(Ptr{Cvoid}(ip)), frames_of, ip)

iscomp(m::Module) = m === Base.Compiler || (parentmodule(m) !== m && m !== Base && m !== Main && m !== Core && iscomp(parentmodule(m)))
function modof(fr)
    li = fr.linfo
    li isa Core.CodeInstance && (li = li.def)
    li isa Core.ABIOverride && (li = li.def)
    if !(li isa Core.MethodInstance)
        # no method instance (code in an image without one): the source file says whose it is
        f = string(fr.file)
        return occursin("Compiler/src", f) ? Base.Compiler : (startswith(f, "./") || occursin("base/", f)) ? Base : nothing
    end
    d = li.def
    return d isa Method ? d.module : d isa Module ? d : nothing
end
const DISPATCH = Set([:jl_apply_generic, :ijl_apply_generic, :apply_generic_reach, :jl_apply_generic_plain, :jl_apply_generic_facts,
    :jl_apply_generic_reach, :ijl_apply_generic_reach, :ijl_invoke, :jl_invoke, :_jl_invoke, :jl_f__apply_iterate, :jl_f_invoke,
    :jl_lookup_generic_, :ijl_invokelatest])
const ALLOC_PREFIX = ("jl_gc_small_alloc", "ijl_gc_small_alloc", "jl_gc_pool_alloc", "ijl_gc_pool_alloc", "jl_gc_alloc", "ijl_gc_alloc",
    "jl_box_", "ijl_box_", "jl_alloc_", "ijl_alloc_", "jl_gc_big_alloc", "ijl_gc_big_alloc", "jl_new_struct", "ijl_new_struct", "jl_svec", "ijl_svec")
const TYPESYS_PREFIX = ("jl_subtype", "ijl_subtype", "subtype", "forall_exists", "exists_subtype", "jl_types_equal", "ijl_types_equal",
    "jl_type_intersection", "ijl_type_intersection", "intersect", "jl_matching_methods", "ijl_matching_methods", "ml_matches",
    "jl_instantiate_type", "ijl_instantiate_type", "inst_", "jl_apply_type", "ijl_apply_type", "jl_inst_arg_tuple_type", "lookup_type",
    "jl_has_free_typevars", "ijl_has_free_typevars", "has_free_typevars", "jl_type_morespecific", "ijl_type_morespecific", "obvious_subtype",
    "jl_obvious_subtype", "ijl_obvious_subtype", "jl_compilation_sig", "jl_normalize_to_compilable", "ijl_normalize_to_compilable", "jl_typemap")
startswith_any(s, ps) = any(p -> startswith(s, p), ps)
isgc(s) = startswith(s, "gc_") || startswith(s, "jl_gc_collect") || startswith(s, "ijl_gc_collect") || startswith(s, "_jl_gc_collect") || startswith(s, "jl_gc_mark") || startswith(s, "gc_mark") || startswith(s, "gc_sweep")
iscodegen(s) = occursin("llvm", lowercase(s)) || startswith(s, "jl_emit") || startswith(s, "emit_") || startswith(s, "jl_compile_codeinst") || startswith(s, "jl_generate_fptr") || startswith(s, "_jl_compile") || startswith(s, "jl_add_to_ee") || startswith(s, "jl_link_global")

const PHASE_FRAMES = Dict(:typeinf => "inference", :typeinf_local => "inference", :abstract_call_gf_by_type => "inference",
    :typeinf_frame => "inference", :typeinf_ext => "inference",
    :optimize => "optimize", :run_passes_ipo_safe => "optimize", :ssa_inlining_pass! => "optimize", :finishinfer! => "inference")

function classify(ips)
    frs = Base.StackTraces.StackFrame[]
    for ip in ips
        append!(frs, lookup(ip))
    end
    # self category: walk outward through C frames
    self = "otherC"; caller = ""
    sawdisp = false; sawalloc = false; sawgc = false; sawts = false; sawcg = false
    for (k, fr) in enumerate(frs)
        if fr.from_c
            s = string(fr.func)
            sawgc |= isgc(s)
            sawalloc |= startswith_any(s, ALLOC_PREFIX)
            sawdisp |= fr.func in DISPATCH
            sawts |= startswith_any(s, TYPESYS_PREFIX)
            sawcg |= iscodegen(s)
            continue
        end
        # the first Julia frame
        m = modof(fr)
        if sawgc
            self = "gc"
        elseif sawalloc
            self = "alloc"
        elseif sawcg
            self = "codegen"
        elseif sawdisp
            self = "dispatch"
            caller = string(m === nothing ? "?" : m, ".", fr.func)
        elseif sawts
            self = "typesys"
        elseif k == 1
            self = m === nothing ? "julia?" : iscomp(m) ? "compiler" : m === Main ? "workload" : "base"
            caller = string(m === nothing ? "?" : m, ".", fr.func)
        else
            self = "otherC"
            caller = string(m === nothing ? "?" : m, ".", fr.func)
        end
        break
    end
    if all(fr -> fr.from_c, frs)
        self = sawgc ? "gc" : sawalloc ? "alloc" : sawcg ? "codegen" : sawdisp ? "dispatch" : sawts ? "typesys" : "otherC"
    end
    # phase: the innermost phase frame
    phase = "run"
    for fr in frs
        if fr.from_c
            iscodegen(string(fr.func)) && (phase = "codegen"; break)
        else
            p = get(PHASE_FRAMES, fr.func, nothing)
            if p !== nothing
                m = modof(fr)
                (m === nothing || iscomp(m)) && (phase = p; break)
            end
        end
    end
    # the folded stack, outermost first
    names = String[]
    for fr in Iterators.reverse(frs)
        if fr.from_c
            push!(names, string(fr.func))
        else
            m = modof(fr)
            push!(names, string(m === nothing ? "" : string(m, "."), fr.func, fr.inlined ? "[i]" : ""))
        end
    end
    return self, phase, caller, join(names, ";")
end

selfc = Dict{String,Int}(); phasec = Dict{String,Int}(); cross = Dict{Tuple{String,String},Int}()
dcaller = Dict{String,Int}(); compself = Dict{String,Int}(); baseself = Dict{String,Int}(); otherc = Dict{String,Int}()
folded = Dict{String,Int}()
for ips in samples
    isempty(ips) && continue
    self, phase, caller, f = classify(ips)
    selfc[self] = get(selfc, self, 0) + 1
    phasec[phase] = get(phasec, phase, 0) + 1
    cross[(phase, self)] = get(cross, (phase, self), 0) + 1
    self == "dispatch" && (dcaller[caller] = get(dcaller, caller, 0) + 1)
    self == "compiler" && (compself[caller] = get(compself, caller, 0) + 1)
    self == "base" && (baseself[caller] = get(baseself, caller, 0) + 1)
    if self == "otherC" || self == "typesys"
        fr = lookup(ips[1])[1]
        k = string(self, ": ", fr.func); otherc[k] = get(otherc, k, 0) + 1
    end
    folded[f] = get(folded, f, 0) + 1
end
ns = sum(values(selfc))
pct(n) = string(lpad(n, 7), "  ", lpad(round(100n / ns; digits = 1), 5), " %")
open(OUT * ".summary", "w") do io
    println(io, header)
    println(io, "b1+b2: ", round(wall; digits = 1), " ms wall, ", ns, " samples every ", delay_ns ÷ 1000, " µs; digests ", string(h1 % UInt32; base = 16), " ", string(h2 % UInt32; base = 16))
    println(io, "\n-- by innermost frame")
    for (k, v) in sort(collect(selfc); by = x -> -x[2]); println(io, rpad(k, 10), pct(v)); end
    println(io, "\n-- by phase")
    for (k, v) in sort(collect(phasec); by = x -> -x[2]); println(io, rpad(k, 10), pct(v)); end
    println(io, "\n-- phase x innermost frame")
    for (k, v) in sort(collect(cross); by = x -> -x[2]); v >= ns ÷ 200 && println(io, rpad(k[1], 10), rpad(k[2], 10), pct(v)); end
    for (title, d) in (("dispatch samples by the Julia frame that made the call", dcaller),
                       ("compiler samples by function (self)", compself), ("Base samples by function (self)", baseself),
                       ("otherC and typesys samples by innermost C function", otherc))
        println(io, "\n-- ", title, " (top 30)")
        for (k, v) in first(sort(collect(d); by = x -> -x[2]), 30); println(io, pct(v), "  ", k); end
    end
end
open(OUT * ".folded", "w") do io
    for (k, v) in folded; println(io, k, " ", v); end
end
println(read(OUT * ".summary", String))
