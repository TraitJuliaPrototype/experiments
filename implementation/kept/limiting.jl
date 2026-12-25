# limiting.jl: where `_hidden_recursion` finds that kept code hid a recursion: the kept code's call, and the question's frame that would have limited it.
# The programs of turnabout.jl, asked for one after another
const HIDDEN = Any[]
src = read(joinpath(@__DIR__, "turnabout.jl"), String)
include_string(Main, replace(src[1:first(findfirst("for i in 1:3", src))-1], "@__DIR__" => repr(@__DIR__)), "turnabout")
src = read(joinpath(pkgdir(TW), "src", "fullytyped.jl"), String)
i = first(findfirst("function _hidden_recursion(", src)); j = last(findnext("\nend\n", src, i))
f = replace(src[i:j], "limiting, under, callers, mine, cycle, caller, callee, several) && c !== own && return true" =>
    "limiting, under, callers, mine, cycle, caller, callee, several) && c !== own && push!(Main.HIDDEN, (caller, callee, several, copy(limiting)))",
    "    work = collect(Any, limiting)\n" => "    isempty(Main.HIDDEN) || return true\n    work = collect(Any, limiting)\n")
Core.eval(TW, Meta.parse(f))
for i in 1:2, (n, s) in programs
    empty!(HIDDEN); t = ask(s)[2]; println("== ", n, " ", t, " ms")
    for (caller, callee, several, by) in HIDDEN
        println("  kept: ", first(string(caller.specTypes), 200), "\n    calls ", first(string(callee.specTypes), 200), several ? " (several)" : "", "\n    limited by, the last: ", first(string(last(collect(by)).specTypes), 200))
    end
end
