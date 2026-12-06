# E-563's regression: the ODE program with callbacks (w158/port/apps/ode_cb.jl) refused by the build with 4 errors at
# `_first_unmet` (hasmethod at an argument typed Any). What does the session's check say, and what does the closed
# check infer for `_signatures(Z)` at the box's `Callable`?
app = abspath(ARGS[1]); include(app)
const TW = TraitWorld
if get(ENV, "PATCH", "") != ""   # the fix of the counts, evaluated into the compiler from julia-next's source
    for (file, fn) in (("typeinfer.jl", "closed_check("), ("abstractinterpretation.jl", "note_closed_operation!("))
        L = readlines(joinpath(dirname(ENV["PATCH"]), file)); a = findfirst(l -> startswith(l, "function " * fn), L)
        b = a + findfirst(l -> l == "end", L[a:end]) - 1
        include_string(Base.Compiler, join(L[a:b], "\n"))
    end
end
# trace: each round's sets whose members grew past the count their split was inferred with
@eval Base.Compiler function closed_candidates_grew(changed::Bool = false)
    grew = false
    k = 0
    for (X, n) in CLOSED_CANDIDATE_COUNTS
        c = closed_candidates(X)
        c === nothing && continue
        if (changed ? length(c) != n : length(c) > n)
            grew = true; k += 1
            k <= 5 && Core.println("    grew: ", X, " counted ", n, " now ", length(c))
        end
    end
    Core.println("  round: ", length(CLOSED_CANDIDATE_COUNTS), " sets counted, ", k, " grew; no member ", CLOSED_NO_MEMBER[], " met ", CLOSED_NO_MEMBER_MET[])
    return grew
end
r = TW.fully_typed(Main.main, (Vector{String},))
println("fully typed: ", TW.isfullytyped(r), " | refusals ", length(r.refusals))
for x in r.refusals; println("REFUSAL ", first(replace(x, "\n" => " "), 300)); end
