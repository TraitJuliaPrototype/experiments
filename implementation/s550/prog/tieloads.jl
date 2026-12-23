# E-947 (c): a tie of two packages and who breaks it, by images, in the order given. pkgs/TB*.
#     julia tieloads.jl <package or @call>...        `@call`: the call at the tie, compiled by facts in this session
using TraitWorld
answer(f, a...) = try string(Base.invokelatest(f, a...)) catch e; e isa MethodError ? (occursin("ambiguous", sprint(showerror, e)) ? "ambiguous" : "no method") : string(typeof(e)) end
mod(n) = (for (id, m) in Base.loaded_modules; id.name == String(n) && return m; end; nothing)
loaded(n) = mod(n) !== nothing
thecall() = loaded(:TBTypes) && loaded(:TBDiag) ? answer(Core.eval(Main, :((a, b) -> $(mod(:TBCore)).gram(a, b))), mod(:TBDiag).DiagA(2.0), mod(:TBTypes).SparseB(3.0)) : "-"
for p in ARGS
    if p == "@call"; println("   gram at the tie: ", Base.invokelatest(thecall)); continue; end
    println("== using ", p); flush(stdout)
    try Core.eval(Main, :(using $(Symbol(p)))) catch e; println("   refused: ", first(split(sprint(showerror, e), "\n"))) end
    flush(stderr)
end
Base.invokelatest(() -> isdefined(Main, :TBUser) && println("TBUser's own code: ", Base.invokelatest(TBUser.answer)))
println("gram at the tie: ", Base.invokelatest(thecall))
