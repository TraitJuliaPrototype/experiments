# Review of open issue 294's fix (f294 69996fbfb2), probe p3b: rule 4's new session sites in TraitReport's report program,
# TraitMakie's kernels `limits`, `barlimits`, `vlimits` at the set `Positions`, called from `datalimits` (README §4.2,
# R4): the session's code of each `datalimits` at its policy, and its record row.
#     VERIFY=0 julia --project=<env-demo> p3b.jl <workspace>/experiments/implementation/w135/apps/report.jl
include(ARGS[1])
const CC = Base.Compiler
using TraitWorld, TraitMakie
@assert precompile(Main.main, (Vector{String},))
PC = TraitMakie.PlotCore
val(a) = a isa GlobalRef ? (isdefined(a.mod, a.name) ? getglobal(a.mod, a.name) : nothing) : a isa QuoteNode ? a.value : a
for P in (PC.Lines, PC.Scatter, PC.Bars, PC.VLines)
    tt = Tuple{typeof(PC.datalimits), P}
    mi = CC.specialize_method(only(Base._methods_by_ftype(tt, 1, Base.get_world_counter())))
    facts = CC.mi_policy_facts_at(mi, true)
    src, _ = only(Base.code_typed_by_type(tt; optimize = true, interp = CC.NativeInterpreter(Base.get_world_counter(); facts)))
    calls = [string(st) for st in src.code if (Meta.isexpr(st, :call) || Meta.isexpr(st, :invoke)) && occursin("limits", string(st))]
    rec, how = CC.call_record_on_demand(mi, Base.get_world_counter(), facts)
    rows = [string("kind ", r.kind, r.flags & CC.CRF_COVERING != 0 ? " covering" : "") for r in rec.rows if r.flags & CC.CRF_NESTED == 0 &&
            (r.callee isa Function && occursin("limits", string(nameof(r.callee))) || any(t -> occursin("limits", string(t)), r.targets))]
    println(P, ": facts ", facts, "; calls ", calls, "; record rows (1 fact, 9 dynamic) ", rows, " (", how, ")")
end
