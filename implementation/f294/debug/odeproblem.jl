# debug (f294 after its review): ODECore's front end in the ODE programs, `ODEProblem`'s keyword body calling
# `_problem_of(f, unwrap(f), …)` with `unwrap(f)` typed by the set `Callable{…}` (frontend.jl:71): does the session's
# code dispatch that call? Its optimized code at its policy, and the record made on demand.
#     julia --project=<the demo environment> odeproblem.jl
using TraitWorld, TraitDifferentialEquations
const CC = Base.Compiler
const OC = TraitDifferentialEquations.ODECore
val(a) = a isa GlobalRef ? (isdefined(a.mod, a.name) ? getglobal(a.mod, a.name) : nothing) : a isa QuoteNode ? a.value : a
lorenz!(du, u, p, t) = (du[1] = 10.0 * (u[2] - u[1]); du[2] = u[1] * (28.0 - u[3]) - u[2]; du[3] = u[1] * u[2] - 8 / 3 * u[3]; nothing)
prob = OC.ODEProblem(lorenz!, [1.0, 0.0, 0.0], (0.0, 1.0))
w = Base.get_world_counter()
for m in methods(getglobal(OC, Symbol("#ODEProblem#26"))), mi in Base.specializations(m)
    ci = mi.cache
    while !(ci.owner === nothing && ci.max_world == typemax(UInt)); isdefined(ci, :next) || break; ci = ci.next; end
    facts = CC.ci_policy_facts(ci)
    src, _ = only(Base.code_typed_by_type(mi.specTypes; optimize = true, interp = CC.NativeInterpreter(w; facts)))
    dyn = [string(st) for st in src.code if Meta.isexpr(st, :call) && val(st.args[1]) === OC._problem_of]
    inv = [string(st.args[1]) for st in src.code if Meta.isexpr(st, :invoke) && occursin("_problem_of", string(st.args[1]))]
    rec, how = CC.call_record_on_demand(mi, w, true)
    rows = rec === nothing ? String[] : [string("pc ", r.pc, " kind ", r.kind, r.flags & CC.CRF_COVERING != 0 ? " covering" : "") for r in rec.rows
            if r.flags & CC.CRF_NESTED == 0 && (r.callee === OC._problem_of || any(t -> (x = t isa Core.CodeInstance ? CC.get_ci_mi(t) : t; x isa Core.MethodInstance && x.def isa Method && x.def.name === :_problem_of), r.targets))]
    println(mi.specTypes, "\n  policy facts ", facts, "; dynamic calls of _problem_of ", dyn, "; invokes ", inv, "\n  record rows (1 fact, 9 dynamic): ", rows, " (", how, ")")
end
