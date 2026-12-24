# julia --project check.jl [value …] [-- way …]: the check of each value printed each way; writes the pairs that pass to `passes.txt`
using TraitWorld
include(joinpath(@__DIR__, get(ENV, "CASES", "cases.jl")))
k = something(findfirst(==("--"), ARGS), length(ARGS) + 1)
vs, ws = ARGS[1:k-1], ARGS[k+1:end]
isempty(vs) && (vs = Cases.NAMES); isempty(ws) && (ws = Cases.WNAMES)
rep = TraitWorld.build_base_report()
for (m, ex) in rep.left_out
    m === Base && (contains(string(ex), "_built_") || contains(string(ex), "nospecialize")) && println("LEFT OUT ", first(string(ex), 200))
end
pass = open(get(ENV, "PASSES", tempname()), "w"); n = [0, 0]
seen = Dict{String,Int}()
for v in vs, w in ws
    T = typeof(Base.invokelatest(Cases.VALUES[v]))
    Cases.applies(w, T) || continue
    r = try fully_typed(Cases.WAYS[w], (T,)) catch e; println("RAISED ", v, " ", w, ": ", first(sprint(showerror, e), 300)); continue end
    if isfullytyped(r)
        println(pass, v, " ", w); n[1] += 1
    else
        n[2] += 1
        c = isempty(r.causes) ? "no method: $(first(string(first(r.nomethods)), 300))" : (c = first(r.causes); string(c.what, " ", c.why))
        key = replace(c, r"^.*reaches" => "reaches"); seen[key] = get(seen, key, 0) + 1
        println("NO ", v, " ", w, " ", seen[key] > 2 ? "(as above) " * first(replace(key, r"\s+" => " "), 120) : replace(string(c), r"\s+" => " "))
    end
    flush(stdout); flush(pass)
end
foreach(((k, n),) -> println(n, "x ", first(k, 400)), sort!(collect(seen); by = last, rev = true))
println("PASS ", n[1], "  REFUSED ", n[2])
