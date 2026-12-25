# fresh.jl ports|comp <entries> [orders] : half 2 and its cost. `fully_typed` at the entries (orders.jl's), one after another in random orders: with the check that the library keeps between
# the questions, and with an empty one for each. Compares the reports as they print, counts the questions that the library asked again from nothing, and times both.
using TraitWorld, Random; ARGS_ = copy(ARGS); const TW_ = TraitWorld
src = read(joinpath(@__DIR__, "orders.jl"), String); empty!(ARGS); append!(ARGS, [ARGS_[1], "check", "1", "2000"])
include_string(Main, replace(src, r"\nmain\(\)\s*$" => "\n"), joinpath(@__DIR__, "orders.jl"))
es = sort!(entries(); by = m -> string(m.specTypes)); shuffle!(Xoshiro(1), es); es = es[1:min(end, parse(Int, ARGS_[2]))]
r3(x) = round(x; digits = 3)
clear() = TW_._drop_kept_checks!()
again() = isdefined(TW_, :_EMPTY_ENTRY) ? TW_._EMPTY_ENTRY[] : nothing
ask(mi) = (t = @elapsed r = TW_.fully_typed_by_type(mi.specTypes); (sprint(show, r) * sprint(show, MIME("text/plain"), r), t))
foreach(ask, es)          # (compiles the check's own code)
alone = IdDict{Any,Any}(); te = Float64[]; for e in es; clear(); (s, t) = ask(e); alone[e] = s; push!(te, t); end
println("EMPTY for each: ", length(es), " entries ", r3(sum(te)), " s, median ", r3(sort(te)[end÷2]), ", max ", r3(maximum(te)), "; fully typed ", count(s -> startswith(s, "FullyTypedReport(fully typed"), values(alone)))
for o in 1:parse(Int, get(ARGS_, 3, "2"))
    clear(); tk = Float64[]; d = n = 0; shuffle!(Xoshiro(o), es)
    for e in es; a = again(); (s, t) = ask(e); push!(tk, t); global d_ = s != alone[e]; d += d_; n += again() !== a; d_ && println("DIFFER ", first(string(e.specTypes), 200), "\n  empty: ", first(alone[e], 600), "\n  kept: ", first(s, 600)); end
    println("KEPT order ", o, ": ", r3(sum(tk)), " s, median ", r3(sort(tk)[end÷2]), ", max ", r3(maximum(tk)), "; asked again from nothing ", n, "; reports that differ from the empty check's ", d)
end
