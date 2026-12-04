# E-547 (4): the compiler's CodeInstances that loading upstream CSV and DataFrames ends, by policy.
# Counts the compiler's CodeInstances of Julia's own owner valid in the latest world before the load,
# and how many of them the load ended (max_world no longer ∞). Also the MethodInstances the
# invalidation log names, of the compiler, as e289/compinv.jl counts them (E-516's 132).
# Usage: julia --project=<env with CSV and DataFrames> compinv.jl
const FACTSBIT = 0x20
iscomp(mod::Module) = (mod === Base.Compiler || (parentmodule(mod) !== mod && mod !== Base && mod !== Main && mod !== Core && iscomp(parentmodule(mod))))
function compiler_cis()
    out = Core.CodeInstance[]
    Base.visit(Core.methodtable) do m
        iscomp(m.module) || return
        for mi in Base.specializations(m)
            ci = isdefined(mi, :cache) ? mi.cache : nothing
            while ci !== nothing
                ci.owner === nothing && ci.max_world == typemax(UInt) && push!(out, ci)
                ci = isdefined(ci, :next) ? ci.next : nothing
            end
        end
    end
    return out
end
has(sym) = Base.Libc.Libdl.dlsym(Base.Libc.Libdl.dlopen(Base.Libc.Libdl.dlpath("libjulia-internal")), sym; throw_error = false) !== nothing
setting = has(:jl_compile_by_facts_all) ? (ccall(:jl_compile_by_facts_all, Cint, ()) != 0 ? "all" : "product") : "vanilla"
cbf = has(:jl_compiler_by_facts) && ccall(:jl_compiler_by_facts, Cint, ()) != 0
before = compiler_cis()
inv = ccall(:jl_debug_method_invalidation, Any, (Cint,), 1)
t = @elapsed @eval using CSV, DataFrames
ccall(:jl_debug_method_invalidation, Any, (Cint,), 0)
mis = [x for x in inv if x isa Core.MethodInstance]
ncomp = count(mi -> mi.def isa Method && iscomp(mi.def.module), mis)
ended = filter(ci -> ci.max_world != typemax(UInt), before)
pol(ci) = (ci.flags & FACTSBIT) != 0 ? :facts : :plain
println("e547 compinv: ", Base.GIT_VERSION_INFO.commit_short, " setting ", setting, cbf ? ", compiler by facts" : "",
        ", image ", basename(unsafe_string(Base.JLOptions().image_file)), "; load ", round(t; digits = 2), " s")
println("  the log names ", length(mis), " MethodInstances, of the compiler ", ncomp)
for p in (:plain, :facts)
    println("  the compiler's ", p, " CodeInstances valid before: ", count(ci -> pol(ci) === p, before),
            ", ended by the load: ", count(ci -> pol(ci) === p, ended))
end
