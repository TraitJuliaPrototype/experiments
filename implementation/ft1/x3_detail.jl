# X-3's detail: for each "no method" statement of a program's closed check, the chain of instances that reach it, each
# with its signature (the instance, not only the line). Run inside x3_programs.jl's environment:
#     julia --project=<env> x3_detail.jl <app.jl>
include(abspath(ARGS[1]))
const CC = Base.Compiler
const V = CC.TrimVerifier
using TraitWorld
sig = Tuple{typeof(Main.main), Vector{String}}
world = Base.get_world_counter()
base = TraitWorld._build_base()
mi = CC.specialize_method(Base._methods_by_ftype(sig, 1, world)[1])
errors, parents = TraitWorld._with_build_settings(() -> CC.closed_check(Any[mi], world, base))
for (warn, e) in errors
    (e isa V.CallMissing && startswith(e.desc, "no method")) || continue
    println("== ", e.desc, ": ", sprint(io -> V.verify_print_stmt(io, e.codeinfo, e.sptypes, e.stmtidx)))
    ci, k = e.codeinst, 0
    seen = Base.IdSet{Any}()
    while ci !== nothing && !(ci in seen) && k < 12
        push!(seen, ci)
        println("   in ", CC.get_ci_mi(ci).specTypes)
        up = get(parents, ci, nothing)
        up === nothing && break
        ci = up[1]; k += 1
    end
end
exit(0)      # (not the program's `@main`)
