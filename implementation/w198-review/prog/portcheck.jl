# w198-review: (1) the open sets of every loaded module, against basemembers.jl's `base_sets()` (Core, Base and the
# library's BaseTraits only); (2) the memberships the ports declare (TraitCSV, TraitTables, TraitDifferentialEquations
# and its libraries), at any set, each concrete member checked by `check_member` as `@implement` checks it, and which
# of them the new supertrait check reaches (`_declared_supersets` of the member's instance non-empty). Lines
# `portcheck: …`.
include(joinpath(@__DIR__, "..", "..", "w198", "basemembers.jl"))
using TraitCSV, TraitTables, TraitDifferentialEquations
const TW = TraitWorld
say(xs...) = println("portcheck: ", xs...)

function allsets()
    out = Any[]; seen = Set{Module}()
    function walk(M::Module)
        M in seen && return; push!(seen, M)
        for n in names(M; all = true)
            isdefined(M, n) || continue
            x = try getglobal(M, n) catch; continue end
            if x isa Module && parentmodule(x) === M && x !== M
                walk(x)
            elseif _bm_isset(x)
                w = (Base.unwrap_unionall(x)::DataType).name.wrapper
                any(y -> y === w, out) || push!(out, w)
            end
        end
    end
    foreach(walk, Base.loaded_modules_array())
    return out
end
S = allsets(); B = base_sets()
notb = [X for X in S if !any(y -> y === X, B)]
byroot = Dict{Module,Vector{Any}}()
for X in notb
    r = Base.moduleroot((Base.unwrap_unionall(X)::DataType).name.module)
    push!(get!(byroot, r, Any[]), X)
end
say("open sets in all loaded modules: ", length(S), "; in base_sets(): ", length(B), "; others: ", length(notb))
for (r, xs) in sort!(collect(byroot); by = p -> string(p[1]))
    say("  sets of ", r, ": ", length(xs), r in (Core, Base) || r === TW ? " -- " * join(string.(xs), ", ") : "")
end

const PORTS = Set{Module}([TraitCSV, TraitTables, TraitDifferentialEquations])
isport(m) = m isa Module && (Base.moduleroot(m) in PORTS || any(p -> occursin(string(p), string(Base.moduleroot(m))), ("ODECore", "TraitArrayTools", "TraitIndexing", "TraitImplicit", "TraitNonlinearSolve", "TraitRodas")))
U = _bm_universe()
n = 0; nsuper = 0; nfam = 0; fails = String[]; superlist = String[]
for X in S
    X === Core.Callable && continue
    for e in ccall(:jl_set_entries_at, Any, (Any,), X)
        getfield(e, :max_world) == typemax(UInt64) || continue
        isport(getfield(e, :declarer)) || continue
        P, I = getfield(e, :member), getfield(e, :instance)
        _bm_kept(P) && continue
        by = getfield(e, :by); how = TW.How(by isa Symbol ? by : nothing)
        Ts = P isa DataType && isconcretetype(P) ? Any[P] : (global nfam += 1; _bm_instances(P, U))
        for T in Ts
            inst = _bm_instance_at(T, P, I)
            global n += 1
            ds = try TW._declared_supersets(inst) catch; Any[] end
            if !isempty(ds)
                global nsuper += 1
                push!(superlist, string(T, " at ", inst, " (", join(string.(ds), ", "), ")"))
            end
            r = try
                _, _, pr = Base.invokelatest(TW.check_member, TW.bare(X), T; stated = inst, how = how)
                isempty(pr) ? "passed" : "failed: " * first(join(pr, " | "), 300)
            catch err
                "raised: " * first(replace(sprint(showerror, err), '\n' => ' '), 300)
            end
            r == "passed" || push!(fails, string(T, " at ", inst, ": ", r))
        end
    end
end
say("port memberships checked: ", n, " (entries at a family or an abstract type: ", nfam, ", expanded at the sample types); the supertrait check reaches ", nsuper, "; failed ", length(fails))
for l in superlist; say("  reached: ", l); end
for l in fails; say("  FAILED: ", l); end
