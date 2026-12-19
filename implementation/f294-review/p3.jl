# Review of open issue 294's rule (f294), probe p3: the report program's calls that the rule took out of reader 12's
# R2 class (README §4.2): TraitCSV's `fillcolumn(::Any, …)` in `readtable` and TraitMakie's `px`, `py` in `drawaxis!`.
# Does the session's code compile them as cases and `MethodError`, or leave them to dispatch? And the session sites
# `fully_typed` reports for the program.
#     VERIFY=0 julia --project=<env-demo> p3.jl <workspace>/experiments/implementation/w135/apps/report.jl
include(ARGS[1])
const CC = Base.Compiler
using TraitWorld, TraitCSV, TraitMakie

r = TraitWorld.fully_typed(Main.main, (Vector{String},))
println("isfullytyped(r) = ", isfullytyped(r), "; session = ", isfullytyped(r; session = true))
println("session sites (", length(r.session_sites), "):")
for s in r.session_sites
    println("    ", s.call, " at ", s.line)
end
@assert precompile(Main.main, (Vector{String},))

val(a) = a isa GlobalRef ? (isdefined(a.mod, a.name) ? getglobal(a.mod, a.name) : nothing) : a isa QuoteNode ? a.value : a
function show_calls(tt, names)
    mi = CC.specialize_method(only(Base._methods_by_ftype(tt, 1, Base.get_world_counter()))::Core.MethodMatch)
    ci = isdefined(mi, :cache) ? mi.cache : nothing
    while ci !== nothing && !(ci.owner === nothing && ci.max_world == typemax(UInt))
        ci = isdefined(ci, :next) ? ci.next : nothing
    end
    println("== ", tt)
    pols = ci === nothing ? (true, false) : (CC.ci_policy_facts(ci),)
    if ci !== nothing
        e = CC.decode_effects(ci.ipo_purity_bits)
        println("  the session's code: policy facts ", CC.ci_policy_facts(ci), ", nortsite ", CC.is_nortsite(e), ", nodyncall ", CC.is_nodyncall(e))
    else
        println("  no session code")
    end
    for facts in pols
        interp = CC.NativeInterpreter(Base.get_world_counter(); facts)
        src, _ = only(Base.code_typed_by_type(tt; optimize = true, interp))
        println("  optimized at facts = ", facts, ":")
        for (i, st) in enumerate(src.code)
            s = sprint(show, st)
            any(n -> occursin(n, s), names) || continue
            kind = Meta.isexpr(st, :call) ? (val(st.args[1]) isa Function && nameof(val(st.args[1])) in Symbol.(names) ? "DYNAMIC CALL" : "call") :
                   Meta.isexpr(st, :invoke) ? "invoke" : ""
            println("    ", i, "  ", kind, "  ", first(s, 220))
        end
        rec, how = CC.call_record_on_demand(mi, Base.get_world_counter(), facts)
        rec === nothing && continue
        for x in rec.rows
            x.flags & CC.CRF_NESTED == 0 || continue
            hit = (x.callee isa Function && string(nameof(x.callee)) in names) ||
                  any(t -> (m = t isa Core.CodeInstance ? CC.get_ci_mi(t) : t; m isa Core.MethodInstance && m.def isa Method && string(m.def.name) in names), x.targets)
            hit && println("    record (", how, ") pc ", x.pc, " kind ", x.kind, " (fact 1, dynamic 9) flags 0x", string(x.flags, base = 16), " targets ", x.targets)
        end
    end
end
CSVColumn = TraitCSV.CSVCore.CSVColumn
show_calls(Tuple{typeof(TraitCSV.CSVCore.readtable), String, UInt8, Vector{CSVColumn}}, ["fillcolumn"])
PC = TraitMakie.PlotCore
show_calls(Tuple{typeof(PC.drawaxis!), PC.Canvas, PC.Axis, Float64, Float64, Float64, Float64}, ["px", "py"])
