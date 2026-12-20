# ne3: what Julia invalidates where the library loads, and after it a core's dependencies and the core: each cause (the
# method inserted, or the tag) with the number of instances it ended, and the instances of Julia's compiler among them
# (`Base.Compiler`'s methods: code a later inference runs, compiled again in the process).
#     julia --project=<env> invload.jl [<package>]
inv = ccall(:jl_debug_method_invalidation, Any, (Cint,), 1)
using TraitWorld
n1 = length(inv)
length(ARGS) >= 1 && @eval using $(Symbol(ARGS[1]))
ccall(:jl_debug_method_invalidation, Any, (Cint,), 0)
println("invload.jl: julia ", Base.GIT_VERSION_INFO.commit_short, "; TraitWorld ", readchomp(`git -C $(pkgdir(TraitWorld)) rev-parse --short HEAD`), "; ", ARGS)
function summarize(inv, from, to, what)
    # the log: instances (with their depth), then a cause: a Method or a type with a tag string after it
    pending = Any[]; causes = Dict{String,Vector{Any}}()
    i = from
    while i <= to
        x = inv[i]
        if x isa Core.MethodInstance
            push!(pending, x); i += 1
            i <= to && inv[i] isa Integer && (i += 1)
        elseif i < to && inv[i + 1] isa String
            k = string(inv[i + 1], ": ", first(string(x), 200))
            append!(get!(() -> Any[], causes, k), pending); empty!(pending); i += 2
        else
            i += 1
        end
    end
    isempty(pending) || append!(get!(() -> Any[], causes, "(no cause)"), pending)
    ncc = 0
    println("== ", what, ": ", sum(length, values(causes); init = 0), " instances, ", length(causes), " causes")
    for (k, v) in sort(collect(causes); by = x -> -length(x[2]))
        cc = filter(mi -> mi.def isa Method && parentmodule(mi.def) === Base.Compiler, v)
        ncc += length(cc)
        (length(v) >= 20 || !isempty(cc)) || continue
        println("  ", lpad(length(v), 5), " (compiler ", length(cc), ")  ", k)
        for mi in cc[1:min(4, end)]
            println("        ", first(string(mi), 200))
        end
    end
    println("  instances of Base.Compiler: ", ncc)
    # the instances a check's first inference compiles again (the compile trace's largest): which cause ended each
    for (k, v) in causes
        for mi in v
            (mi.def isa Method && (mi.def.name in (:typeinf_local, :abstract_call_gf_by_type, :finish_cycle, :finishinfer!) ||
                                   occursin("BoundsInterp", string(mi.specTypes)))) || continue
            println("  ended: ", first(string(mi), 150), "\n      by ", first(k, 200))
        end
    end
end
summarize(inv, 1, n1, "the library's load")
length(ARGS) >= 1 && summarize(inv, n1 + 1, length(inv), string(ARGS[1], "'s load"))
