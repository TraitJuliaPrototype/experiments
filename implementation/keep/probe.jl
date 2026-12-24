# probe.jl: of a session's first check of the target program (E-972's session), what could be kept from an earlier session?
# Each code instance the check made, by its method's package, by whether it read the program's members (itself, or by a callee it
# rests on), and by whether its signature names a type of the session's own (`Main`). Times: the instances' own inference times.
using TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations, Statistics
const CC = Core.Compiler
for p in split(read(joinpath(@__DIR__, "..", "sch", "sessions", "target.jl"), String), r"^#-- "m)[2:end]
    name, body = split(p, '\n'; limit = 2)
    startswith(name, "7 the binary") && break
    startswith(name, "1 using") && continue
    redirect_stdout(() -> include_string(Main, body, "REPL[1]"), devnull)
end
main_ = Base.invokelatest(getglobal, Main, :main)
TraitWorld._build_base()
t = time_ns()
TraitWorld.fully_typed_by_type(Base.signature_type(main_, (Vector{String},)); beside = TraitWorld._beside_main())
println("the check: ", round(Int, (time_ns() - t) / 1e6), " ms")
keep = only([c for (k, c) in TraitWorld._CHECKS_KEPT if !(k isa Tuple)])
codes = Any[ci for ci in keep.codes if ci.max_world == typemax(UInt)]
println("code instances made: ", length(keep.codes), ", valid: ", length(codes), ", instances that read members: ", length(keep.opinsts))
own(ci) = Float64(reinterpret(Float16, ci.time_infer_self))          # (seconds, stored as the bits of a Float16)
ofsession(@nospecialize(x), d = 0) = x isa DataType ? (parentmodule(x) === Main || (d < 12 && any(p -> ofsession(p, d + 1), x.parameters))) :
    x isa UnionAll ? ofsession(Base.unwrap_unionall(x), d) : x isa Union ? ofsession(x.a, d) || ofsession(x.b, d) :
    x isa TypeVar ? ofsession(x.ub, d) : x isa Core.TypeofVararg ? (isdefined(x, :T) && ofsession(x.T, d)) : false
# what rests on a member's answer: the readers, and their callers through the edges
reads = Set{Any}(keep.opinsts); callers = IdDict{Any,Vector{Any}}()
for ci in codes, e in ci.edges
    e isa Core.CodeInstance && (e = CC.get_ci_mi(e))
    e isa Core.MethodInstance && push!(get!(() -> Any[], callers, e), CC.get_ci_mi(ci))
end
work = collect(Any, reads)
while !isempty(work)
    for c in get(callers, pop!(work), ()); c in reads || (push!(reads, c); push!(work, c)); end
end
rows = Dict{Any,Vector{Float64}}()
for ci in codes
    mi = CC.get_ci_mi(ci); m = mi.def.module
    k = (string(Base.moduleroot(m)), mi in reads ? "reads members" : ofsession(mi.specTypes) ? "a type of the session" : "neither")
    r = get!(() -> [0.0, 0.0, 0.0], rows, k); r[1] += 1; r[2] += own(ci)
    (mi in keep.opinsts) && (r[3] += 1)
end
total = sum(r -> r[2], values(rows))
println("inference, the instances' own times summed: ", round(total; digits = 2), " s")
for w in ("neither", "a type of the session", "reads members")
    rs = [r for (k, r) in rows if k[2] == w]
    println(rpad(w, 24), lpad(Int(sum(r -> r[1], rs; init = 0.0)), 7), " instances ", lpad(round(100 * sum(r -> r[2], rs; init = 0.0) / total; digits = 1), 6), " % of the time")
end
for (k, r) in first(sort(collect(rows); by = x -> -x[2][2]), 24)
    println("  ", rpad(k[1], 28), rpad(k[2], 24), lpad(Int(r[1]), 6), lpad(round(1000r[2]; digits = 0), 8), " ms")
end
# the check's parts: with everything kept (the same entry again), and after the program's own entry changed
sig = Base.signature_type(main_, (Vector{String},))
for what in ("the check again, nothing changed", "once more")
    t1 = time_ns(); TraitWorld.fully_typed_by_type(sig; beside = TraitWorld._beside_main()); println(what, ": ", round(Int, (time_ns() - t1) / 1e6), " ms")
end
# what keeping it would cost: the typed code of the instances that depend on nothing of the program, as an image holds it
kept = Any[ci for ci in codes if !(CC.get_ci_mi(ci) in reads) && !ofsession(CC.get_ci_mi(ci).specTypes)]
kinds = Dict{Any,Int}(); for ci in kept; k = isdefined(ci, :inferred) ? typeof(ci.inferred) : :none; kinds[k] = get(kinds, k, 0) + 1; end
println("held as: ", kinds)
function sizes(cis)
    strs = Any[]; tc = 0
    for ci in cis
        (isdefined(ci, :inferred) && ci.inferred isa Union{Core.CodeInfo,String}) || continue
        m = CC.get_ci_mi(ci).def; s = ci.inferred
        s isa Core.CodeInfo && (t = time_ns(); s = ccall(:jl_compress_ir, String, (Any, Any), m, s); tc += time_ns() - t)
        push!(strs, (ci, s))
    end
    return strs, tc
end
strs, tc = sizes(kept)
println("compressed: ", length(strs), " trees, ", round(sum(x -> sizeof(x[2]), strs) / 2^20; digits = 1), " MB, in ", round(Int, tc / 1e6), " ms")
un(strs) = for (ci, s) in strs; Base._uncompressed_ir(ci::Core.CodeInstance, s::String); end
un(strs[1:1]); td = time_ns(); un(strs); println("read back: ", round(Int, (time_ns() - td) / 1e6), " ms")
println("edges: ", sum(ci -> length(ci.edges), kept), "; a record of its calls: ", count(ci -> isdefined(ci, :analysis_results) && ci.analysis_results !== nothing, kept), " instances")
