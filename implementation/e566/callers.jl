# W-191: who reaches a given instance in a program's closed check? The check's own record of each instance's
# caller (Compiler.closed_check's `parents`), printed as chains from each instance whose method matches PATTERN.
#     julia --project=forks/env_forks callers.jl <prog.jl> <name> <pattern> [n]
using TraitWorld
prog, name, pat = ARGS[1], ARGS[2], Regex(ARGS[3]); nmax = length(ARGS) > 3 ? parse(Int, ARGS[4]) : 12
include(prog)
f = getfield(Main, Symbol(name))
CC = Base.Compiler
sig = Base.signature_type(f, (Vector{String},))
mi = Base.invokelatest(CC.specialize_method, only(Base._methods_by_ftype(sig, -1, Base.get_world_counter())))
world = Base.get_world_counter()
CC.CLOSED_REPORT[] = true
# the check resets its records when it ends: keep a copy of the flows before each reset
const SNAP = Any[]
Core.eval(CC, quote
    function closed_used_reset!()
        if CLOSED_REPORT[] && !isempty(CLOSED_FLOWS)
            push!(Main.SNAP, (copy(CLOSED_FLOWS), copy(CLOSED_FLOW_SITES)))
        end
        CLOSED_NO_MEMBER[] = false
        CLOSED_NO_MEMBER_MET[] = false
        empty!(CLOSED_USED_TYPES)
        empty!(CLOSED_USED_AT)
        empty!(CLOSED_FLOWS)
        empty!(CLOSED_FLOW_SITES)
        empty!(CLOSED_SET_PLACES)
        empty!(CLOSED_PLACE_OF)
        empty!(CLOSED_UNIONALL_PLACES)
        empty!(CLOSED_SITE_TYPES)
        CLOSED_USED_PAIRS[] = 0
        closed_memo_reset!()
        return nothing
    end
end)
errors, parents, members, rounds = Base.invokelatest(CC.closed_check, Any[mi], world)
println("snapshots: ", length(SNAP))
flows, sites = isempty(SNAP) ? (CC.CLOSED_FLOWS, CC.CLOSED_FLOW_SITES) : last(SNAP)
# the flows into a place typed by a set, each with the instance that made it and that instance's callers
byci = Dict{Any,Any}()
for (k, v) in parents
    byci[k isa Core.CodeInstance ? Base.Compiler.get_ci_mi(k) : k] = v
end
for (P, from) in flows
    CC.closed_set_place(P) || continue
    for S in from
        site = get(sites, Pair{Any,Any}(S, P), nothing)
        println("flow: ", S, " -> ", P, "   in ", site)
        q = site === nothing ? nothing : get(byci, site, nothing); d = 0
        while q !== nothing && d < 10
            c = q isa Tuple ? q[1] : q
            println("   <- ", c isa Core.CodeInstance ? Base.Compiler.get_ci_mi(c) : c, q isa Tuple ? "  @" * string(q[2]) : "")
            q = get(parents, c, nothing); d += 1
        end
    end
end
println("closed check: ", length(errors), " errors, ", rounds, " rounds, ", length(parents), " instances")
global shown = 0
name_of(x) = x isa Core.CodeInstance ? sprint(show, Base.Compiler.get_ci_mi(x)) : sprint(show, x)
println("keys: ", isempty(parents) ? "none" : typeof(first(keys(parents))))
for (m, p) in parents
    occursin(pat, name_of(m)) || continue
    global shown += 1; shown > abs(nmax) && break
    println("== ", name_of(m))
    nmax < 0 && continue
    q = p; d = 0
    while q !== nothing && d < 14
        println("   <- ", name_of(q))
        q = get(parents, q, nothing); d += 1
    end
end
exit(0)
