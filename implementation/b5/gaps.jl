# E-922, the other half: entries that pass the check, each then checked as a build of its own. A pass with errors is a hole
# between the verdict and the build. `ctl_*`: controls.
include("onepass.jl")
include("prog/gaps.jl")
r = check_bounds(Gaps); world = Base.get_world_counter()
where_of(e) = e isa CC.TrimVerifier.CallMissing ? string(sh(CC.get_ci_mi(e.codeinst).def, 70), " :: ", sh(sprint(io -> CC.TrimVerifier.verify_print_stmt(io, e.codeinfo, e.sptypes, e.stmtidx)), 90)) : sh(sprint(showerror, e), 160)
tab = Dict{Any,Int}()
for v in r.verdicts
    ms = Base._methods_by_ftype(v.sig, 1, world); mi = CC.specialize_method(ms[1])
    es = TW._with_build_settings(() -> CC.closed_check(Any[mi], world, BASE))[1]
    bad = [e.second for e in es if !e.first && !(e.second isa CC.TrimVerifier.DeclaredWider) && !(e.second isa CC.TrimVerifier.NoMethod)]
    k = (v.verdict, isempty(bad)); tab[k] = get(tab, k, 0) + 1
    println(rpad(v.method.name, 14), rpad(v.verdict, 9), "build errors ", length(bad), isempty(bad) ? "" : string("   ", where_of(bad[1])), v.verdict === :pass ? "" : string("   | ", sh(v.faults[1].what, 130)))
end
println("(verdict, builds) => entries: ", tab)
