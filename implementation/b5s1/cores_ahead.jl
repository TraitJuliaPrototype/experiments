# E-940: the two cores, each entry's state, what the added closed checks cost, and each entry built whole at example types
# (b5's protocol: a stand-in at Float64, a column at Vector{Float64}). Gate n239's second half.
using TraitWorld
const CC = Base.Compiler; const TW = TraitWorld; const B = TW.Bounds
import TraitTables, TraitDifferentialEquations
function entry_instance(sig)
    sub(T, d = 0) = d > 12 ? T : T isa DataType && T.name === (TW.Opaque.body::DataType).name ? Float64 :
        T isa DataType && T.name.name === :Dynamic && occursin("Column", string(T)) ? Vector{Float64} :
        T isa DataType && !isempty(T.parameters) ? T.name.wrapper{Any[sub(p, d + 1) for p in T.parameters]...} : T
    sub(sig)
end
wrong = 0
println("the first closed check of the process (its code compiled): ", @elapsed(B.ask_build(Tuple{typeof(string),Int}, Base.get_world_counter(), TW._build_base())), " s")
for M in (TraitTables.TableCore, TraitDifferentialEquations.ODECore)
    r = builds_ahead(M); r2 = builds_ahead(M)
    println("### ", M, ": check ", round(r.check_seconds; digits = 2), " s, asking ", round(r.ask_seconds; digits = 2), " s, closed checks run ", r.asked,
            "; asked again in the same world: ", round(r2.ask_seconds; digits = 4), " s, ", r2.asked)
    show(stdout, MIME"text/plain"(), r); println()
    world = Base.get_world_counter(); base = TW._build_base(); tab = Dict{Any,Int}(); un = Dict{String,Int}()
    for e in r.entries
        e.verdict.verdict === :pass || continue
        for (s, a) in e.asked; a.state === :unbacked && (un[string(a.why, "  ", TW._callform(s))] = get(un, string(a.why, "  ", TW._callform(s)), 0) + 1); end
        sig = try entry_instance(e.verdict.sig) catch; nothing end
        k = sig === nothing || !Base.isdispatchtuple(sig) || occursin("Dynamic{", string(sig)) ? :not_asked : B.ask_build(sig, world, base).state
        tab[(e.state, k)] = get(tab, (e.state, k), 0) + 1
        global wrong += e.state === :builds && k === :fails
    end
    println("(state, the whole entry at example types) => passed entries: ", sort!(collect(tab); by = string))
    for (w, n) in sort!(collect(un); by = x -> -x[2]); println("  unbacked ", n, "x ", first(w, 200)); end
end
println("entries that `builds` and do not: ", wrong)
