# rest.jl <program.jl>...: a program's check with the search for callers taken out (as a build's, but for the callers its queue reaches): what rests on ended code, with trees
include(joinpath(ENV["K"], "cases.jl")); ENV["PATCH"] == "1" && include(joinpath(ENV["PH"], "fix951.jl")); Base.invokelatest(break_rule!, get(ENV, "BREAK", "callers"))
for f in ARGS
    m = Module(:P); Core.eval(m, :(include(x) = Base.include($m, x))); Base.include(m, f); mainf = Base.invokelatest(getglobal, m, :main)
    Base.invokelatest() do
        TW._drop_kept_checks!(); v = verdict(mainf); (n, found) = rests_on_ended()
        println("== ", basename(f), ": ", v[1] ? "accepted" : "refused", ", resting on ended code ", length(found)); foreach(x -> println("  ", x), unique(found))
        get(ENV, "TREES", "") == "1" && each_code() do ci
            ci.owner isa CC.ClosedCheck && parentmodule(CC.get_ci_mi(ci).def) === m || return
            println(ci.def, " ", ci.max_world == typemax(UInt) ? "holds" : "ENDED", " id ", objectid(ci) % 10000, " edges ", [string(e.def, "#", objectid(e) % 10000) for e in ci.edges if e isa Core.CodeInstance])
            ci.inferred isa Core.CodeInfo && for st in ci.inferred.code; println("      ", Meta.isexpr(st, :invoke) ? string("invoke #", objectid(st.args[1]) % 10000, " ", st.args[2:end]) : st); end
        end
    end
end; flush(stdout); ccall(:_exit, Cvoid, (Cint,), 0)
