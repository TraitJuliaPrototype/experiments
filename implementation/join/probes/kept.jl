# kept.jl: the verdicts about the modules typed whole, in one process: SIDE=keep, as a session gives them, with what earlier sessions' checks left (stage keep's
# image); SIDE=never, from nothing (../../kept/sides.jl). Asked of each module: the bounds check of every entry (engine on), the closed check of the module, and
# `fully_typed` at each concrete signature its image has. A line of ANSWERS for each question; `sides.py` compares.
# EDIT: what the session defines before its first question (join: an edit between the sessions). ODECore and TraitArrayTools are asked too.
using TraitWorld, TraitTables, TraitCSV, TraitMakie, TraitDifferentialEquations
const TW = TraitWorld; include(joinpath(@__DIR__, "..", "..", "kept", "sides.jl"))
mod(n) = only(m for m in Base.loaded_modules_array() if nameof(m) === n)
const MODS = Any[TraitTables.TableCore, TraitCSV.CSVCore, TraitMakie.PlotCore, TraitMakie.Backend, mod(:TraitArrayTools), mod(:ODECore)]
put(id, verdict, decides, text, ms) = open(io -> print(io, join((id, verdict, decides, text, string(ms)), '\x1f'), '\x1e'), ENV["ANSWERS"], "a")
line(x) = replace(string(x), r"\s+" => " ")
ms(t) = round((time_ns() - t) / 1e6, digits = 1)
# (the signatures before any question, so that both sides ask the same)
const SIGS = [M => sort!(unique(Any[mi.specTypes for m in TW.package_entries(M; own = true) for mi in Base.specializations(m) if mi isa Core.MethodInstance && isdispatchtuple(mi.specTypes) && isdefined(mi, :cache)]); by = string) for M in MODS]
get(ENV, "EDIT", "") == "" || include_string(Main, ENV["EDIT"])
function run()
    for (M, sigs) in SIGS
        if isdefined(TW, :Bounds)
            before_question(); t = time_ns(); r = check_bounds(M); d = ms(t)
            for (i, v) in enumerate(r.verdicts)
                put("bounds $(nameof(M)) $i $(line(v.method.sig))", v.verdict === :pass ? "accepted" : string(v.verdict), string(length(v.residuals)), line([(f.kind, f.what, f.line) for f in [v.faults; v.residuals]]), i == 1 ? d : 0)
            end
        end
        before_question(); t = time_ns(); r = TW.check_fully_typed(M; own = true)
        put("closed $(nameof(M))", isfullytyped(r) ? "accepted" : "refused", string(length(r.methods)), sprint(show, MIME("text/plain"), r), ms(t))
        for s in sigs
            before_question(); t = time_ns()
            r = try TW.fully_typed_by_type(s) catch e; not_asked(line(s), e); continue end
            answer("at " * line(s), r, ms(t))
        end
    end
    l = TW._LIST_LOADED[]
    println("SIDE ", NEVER ? "never" : "keep", "  the image loaded: ", l === nothing ? "none" : string(l[1], ", ", l[3], " bytes, packages ", length(l[2])), "; questions at types ", sum(length(last(x)) for x in SIGS), "; kept instances noted ", length(TW._LEFT))
end
Base.invokelatest(run)
