# limiting.jl: the frames that would have limited a call of the question's own code (`_hidden_recursion`), and how much is kept for none because of them
include(joinpath(@__DIR__, "session.jl"))
const LIMITING = Any[]
src = read(joinpath(pkgdir(TW), "src", "fullytyped.jl"), String)
i = first(findfirst("function _hidden_recursion(", src)); j = last(findnext("\nend\n", src, i))
f = replace(src[i:j], "    work = collect(Any, limiting)\n" => """
    for a in limiting; push!(Main.LIMITING, a); println("  limits: ", a.specTypes); end
    for (caller, callee, several, kept) in calls
        as = get(above, callee.def, nothing); (as === nothing || cycle[callee.def] !== get(cycle, caller.def, 0)) && continue
        l = IdSet{Any}(); any(a -> _limited(callee, a, caller, several), as) && _meets!(l, callers, mine, cycle, caller, callee, several) || continue
        println("  call of ", callee.specTypes, "\\n     in ", caller.specTypes, several ? " (several)" : "", kept ? " KEPT" : "", "\\n     by ", length(l), " frames, one ", first(l).specTypes)
    end
    nr = length(keep.reads); work = collect(Any, limiting)
""", "    return false\nend" => "    println(\"  the question's instances \", length(mine), \", noted \", length(keep.reads) - nr)\n    return false\nend")
Core.eval(TW, Meta.parse(f))
for (n, s) in ("second" => M2, "target" => M1); println(n); ask(s); end
