# rand.jl <seed> <lookups> <events>: random lookups (gen.jl) in one session. Each caller is compiled; after each event (a membership declared) every caller's code that still holds is asked whether
# its lookup finds the methods it recorded. STALE: it finds one more, and concrete types reach it, though the code holds. LOOSE: the lookup differs, and no such types were found (a meet that is
# an upper bound, or a method that others now cover whole): the old code answers as the new. EARLY: code ended though its lookup finds the same methods (no fault; the fewer the better). Ended code is made again.
using TraitWorld; Base.CoreLogging.disable_logging(Base.CoreLogging.Warn); include("gen.jl")
seed, nl, ne = parse.(Int, ARGS); rng = Xoshiro(seed); const M = Module(:R); Core.eval(M, :(using TraitWorld; eval(x) = Core.eval(@__MODULE__, x))); ev(s) = Core.eval(M, Meta.parseall(s))
haskey(ENV, "NOWALK") && ccall(:jl_set_membership_walk_invalidates, Cint, (Cint,), 0)   # (a test of the records: a membership's walk ends no code; it still lowers the dispatch caches)
haskey(ENV, "WALKEDTOO") && ccall(:jl_set_drops_walked_too, Cvoid, (Cint,), 1)   # (a test build only, README: the drops left to the walk are recorded as well)
ev(TYPES); ls = Any[]; hist = String[]
for e in shuffle(rng, EVENTS)[1:4]; try ev("@implement $e"); push!(hist, e); catch; end; end
for i in 1:nl
    l = lookup(rng, i)
    try ev(l.pre); catch e; println("PRE ", l.pre, " ", first(sprint(showerror, e), 200)); continue; end
    for m in l.methods; try ev(m); catch; end; end
    ev(l.caller); push!(ls, l)
end
fn(l) = Base.invokelatest(getglobal, M, Symbol(:c, l.name)); ty(l) = Base.invokelatest(getglobal, M, Symbol(:H, l.name))
make(l) = Base.invokelatest(precompile, fn(l), (ty(l),))
foreach(make, ls); stale = loose = early = right = nw = np = calls = 0; dead = IdSet{Any}()
for l in ls, c in Base.invokelatest(codes, fn(l)); global nw += wides(c); global np += pairs(c); global calls += 1; end
for e in shuffle(rng, EVENTS)[1:ne]
    ok = try ev("@implement $e"); true catch; false end; ok || continue; push!(hist, e)
    for l in ls
        redo = false
        for c in Base.invokelatest(codes, fn(l))
            c in dead && continue
            d = changed(c)
            if holds(c) && d !== nothing
                x = Base.invokelatest(diff, c); g = Any[]; for t in GROUND; try push!(g, ev(t)); catch; end; end
                cs = Any[]; for t in ("typeof(g$(l.name))", "Fn$(l.name){D1}", "Fn$(l.name){D2}", "Fn$(l.name){Int}", "Type{W$(l.name)}", "Type{W$(l.name){D1}}", "Type{D1}"); try push!(cs, ev(t)); catch; end; end
                w = nothing; for m in x[2]; w === nothing && (w = Base.invokelatest(witness, x[1], m, g, cs)); end
                w === nothing && (global loose += 1; push!(dead, c); redo = true; haskey(ENV, "LOOSE") && println("LOOSE lookup $(l.name) at ", l.types, " after `", e, "` methods ", l.methods); continue)
                d = string(w, " | ", d)
            end
            if holds(c); d === nothing || (global stale += 1; push!(dead, c); redo = true; println("STALE seed $seed lookup $(l.name) after `", e, "` of ", hist, "\n    at ", l.types, "\n    methods ", l.methods, "\n    ", first(d, 400)))
            else; push!(dead, c); redo = true; d === nothing ? (global early += 1; haskey(ENV, "EARLY") && println("EARLY lookup $(l.name) at ", l.types, " after `", e, "` methods ", l.methods)) : (global right += 1); end
        end
        redo && make(l)
    end
end
println("seed $seed lookups $(length(ls)) codes $calls events $(length(hist)) ended-right $right ended-early $early loose $loose stale $stale; records at first: pairs $np wide $nw")
