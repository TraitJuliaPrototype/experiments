# W-176: which of the unrelated loads ends which compiled code of the loaded packages, and through which method.
# Loads CSV and DataFrames (the forks' environment), runs E-511's work once, then loads each package of ARGS
# one at a time under Julia's invalidation log; after each load it counts the CodeInstances of the watched
# packages that are valid no more, and prints the methods whose insertion ended them, with the instances
# ended at depth 1 (the callers whose edge the new method broke).
# Usage: julia --project=<env> whoends.jl <csv file> <Package>...
using CSV, DataFrames, Statistics
const WATCH = (:CSV, :DataFrames, :Tables, :PooledArrays, :PrettyTables, :Statistics)
rootname(m::Module) = nameof(Base.moduleroot(m))
function valid_cis()
    s = Dict{Symbol,Int}()
    Base.visit(Core.methodtable) do m
        r = rootname(m.module); r in WATCH || return
        for mi in Base.specializations(m)
            ci = isdefined(mi, :cache) ? mi.cache : nothing
            while ci !== nothing
                ci.owner === nothing && ci.max_world == typemax(UInt) && (s[r] = get(s, r, 0) + 1)
                ci = isdefined(ci, :next) ? ci.next : nothing
            end
        end
    end
    return s
end
work(path) = (df = CSV.read(path, DataFrame); combine(df, names(df) .=> mean); describe(df); sort(df, 1); nothing)
t = @elapsed work(ARGS[1]); println("the work, first: ", round(1000t; digits = 1), " ms")
for p in ARGS[2:end]
    before = valid_cis()
    log = ccall(:jl_debug_method_invalidation, Any, (Cint,), 1)
    tl = @elapsed Base.require(Main, Symbol(p))
    ccall(:jl_debug_method_invalidation, Any, (Cint,), 0)
    after = valid_cis()
    lost = Dict(k => before[k] - get(after, k, 0) for k in keys(before) if before[k] > get(after, k, 0))
    println("\n== load ", p, " (", round(1000tl; digits = 1), " ms): ended ", isempty(lost) ? "nothing watched" : join(["$k $v" for (k, v) in lost], ", "))
    # the log: MethodInstances with their depth, each tree closed by its cause (a Method and a tag)
    cause = Dict{Any,Int}(); roots1 = Dict{Any,Vector{String}}()
    pending = Any[]
    i = 1
    while i <= length(log)
        x = log[i]
        if x isa Core.MethodInstance && i < length(log) && log[i+1] isa Int32
            push!(pending, (x, log[i+1])); i += 2; continue
        elseif x isa Method || (x isa Core.MethodInstance && i < length(log) && log[i+1] isa String)
            # the cause of the pending trees
            w = [mi for (mi, d) in pending if mi.def isa Method && rootname(mi.def.module) in WATCH]
            if !isempty(w)
                key = x isa Method ? string(x.module, ".", x.name, " ", x.file, ":", x.line) : string("MI ", x.specTypes)
                cause[key] = get(cause, key, 0) + length(w)
                d1 = [string(mi.def.module, ".", mi.def.name) for (mi, d) in pending if d == 1 && mi.def isa Method && rootname(mi.def.module) in WATCH]
                append!(get!(roots1, key, String[]), d1)
            end
            empty!(pending); i += (i < length(log) && log[i+1] isa String) ? 2 : 1; continue
        end
        i += 1
    end
    for (k, v) in sort(collect(cause); by = x -> -x[2])[1:min(end, 8)]
        r = roots1[k]; u = unique(r)
        println("  ", lpad(v, 5), " watched instances ended by ", k)
        isempty(u) || println("        at depth 1: ", join(first(u, 6), ", "), length(u) > 6 ? " …" : "")
    end
end
t = @elapsed work(ARGS[1]); println("\nthe work after the loads: ", round(1000t; digits = 1), " ms")
