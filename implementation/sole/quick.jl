# may a session's code of a call answer for a build of it? Each call the check of a module asked, by what its session code says (no call left to dispatch,
# every call with its method, `reach_of`) against what the closed check said, and the closed checks' time on each side. julia quick.jl <module>
using TraitWorld
for p in (:TraitTables, :TraitCSV, :TraitMakie, :TraitDifferentialEquations)
    Base.find_package(string(p)) === nothing || (@eval using $p)
end
const TW = TraitWorld; const B = TW.Bounds; const CC = B.CC; const N = Symbol(ARGS[1])
Base.find_package(string(N)) === nothing || try Base.require(Main, N) catch; end
const M = N === :TableCore ? TraitTables.TableCore : N === :CSVCore ? TraitCSV.CSVCore : N in (:PlotCore, :Backend) ? getglobal(TraitMakie, N) : only(m for m in Base.loaded_modules_array() if nameof(m) === N)
r = check_bounds(M); world = Base.get_world_counter(); base = TW._build_base()
sigs = Any[]; for v in r.verdicts; v.sig === nothing && continue; for (s, _) in first(B.calls_out(v, world)); (CC.has_standin(s) || B.names_box(s)) && continue
    for c in something(B.concrete_calls(s), Any[s]); any(x -> x === c, sigs) || push!(sigs, c); end; end; end
function quick(c)
    mm = first(CC._findsup(c, nothing, world)); mm === nothing && return false
    B.julias_code(mm.method) || return false
    ci = B.own_policy_code(mm, world); ci isa Core.CodeInstance || return false
    q = B.reach_of(ci); return q.complete && isempty(q.lacks) && isempty(q.methods)
end
qs = Bool[quick(c) for c in sigs]
A = B.Asking(world, base); n = Dict{Any,Int}(); t = Dict(true => 0.0, false => 0.0)
B.ask_build(A, Tuple{typeof(+),Int,Int})
for pass in (false, true), (c, q) in zip(sigs, qs)
    q === pass || continue
    t0 = time(); a = B.ask_build(A, c); t[q] += time() - t0
    clean = a.state === :builds && isempty(a.none)
    k = (q ? "quick yes" : "asked", clean ? "clean" : string(a.state, isempty(a.none) ? "" : string(" none:", join(unique(last.(a.none)), ","))))
    n[k] = get(n, k, 0) + 1
    q && !clean && println("MISS\t$N\t$c\t$(a.why)\t$(a.none)")
end
println("QUICK\t$N\t", join(("$(k[1]) $(k[2]) $v" for (k, v) in sort!(collect(n); by = string)), "; "), "\ttime: those asked first $(round(t[false]; digits = 2)) s, then those with a quick yes $(round(t[true]; digits = 2)) s")
