# debug (f294 after its review): the report program's session sites the fix adds, TraitMakie's `datalimits(p::…)`
# calling the kernels `limits`, `barlimits`, `vlimits` at the field's trait `Positions` (one covering match at a set,
# `@specialize`): does the session's code dispatch the call? The optimized code at the facts policy, and the record made
# on demand.
#     julia --project=<the demo environment> limits.jl
using TraitWorld, TraitMakie
const CC = Base.Compiler
const PC = TraitMakie.PlotCore
val(a) = a isa GlobalRef ? (isdefined(a.mod, a.name) ? getglobal(a.mod, a.name) : nothing) : a isa QuoteNode ? a.value : a
w = Base.get_world_counter()
for T in (PC.Lines, PC.Scatter, PC.Bars, PC.VLines, PC.Poly, PC.Labels)
    sig = Tuple{typeof(PC.datalimits), T}
    src, _ = only(Base.code_typed_by_type(sig; optimize = true, interp = CC.NativeInterpreter(w; facts = true)))
    dyn = [string(st) for st in src.code if Meta.isexpr(st, :call) && val(st.args[1]) in (PC.limits, PC.barlimits, PC.vlimits)]
    inv = count(st -> Meta.isexpr(st, :invoke), src.code)
    mi = CC.specialize_method(only(Base._methods_by_ftype(sig, 1, w)))
    rec, how = CC.call_record_on_demand(mi, w, true)
    kinds = rec === nothing ? "none" : join([string(r.kind, r.flags & CC.CRF_COVERING != 0 ? "/covering" : "") for r in rec.rows if r.flags & CC.CRF_NESTED == 0 && (r.callee in (PC.limits, PC.barlimits, PC.vlimits) || any(t -> (m = t isa Core.CodeInstance ? CC.get_ci_mi(t) : t; m isa Core.MethodInstance && m.def isa Method && m.def.name in (:limits, :barlimits, :vlimits)), r.targets))], ",")
    println(T, ": dynamic calls of the kernels ", dyn, "; invokes ", inv, "; record rows (kind 1 fact, 9 dynamic): ", kinds, " (", how, ")")
end
