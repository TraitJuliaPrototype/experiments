# Gate (stage ends, E-988, finding 338; compiler §10.4): a family's member whose check failed at its first use is checked again once a method is defined or a declaration made:
# the use passes as if the method had come first. A check that still fails raises the same error, and is made once per world.
# Programs: `../ends/failed.jl`, five histories, three traits, five uses. On fcec20aeef 32 of its 75 answers stay the failure's.
# project: TraitWorld
using TraitWorld
const J = joinpath(Sys.BINDIR, Base.julia_exename())
s = read(ignorestatus(pipeline(`$J --startup-file=no --project=$(Base.active_project()) $(joinpath(@__DIR__, "..", "ends", "failed.jl"))`; stderr = devnull)), String)
foreach(l -> println("    ", l), filter(contains("WRONG"), split(s, '\n'))); ok = occursin(r"answers 75, wrong 0\n", s)
println(ok ? "PASS " : "FAIL ", "the histories: ", last(split(rstrip(s), '\n')))
# a failure stays one while nothing mends it, with the same message, and the member next to it keeps its pass
@trait Grow begin gsz(x::Grow)::Int end
struct FX{P}; x::P; end
@implement Grow FX{P} where {P}
gsz(w::FX{Int}) = 3; gsz(w::FX{String}) = 1.5
use(w) = (v = Vector{Grow}(undef, 1); v[1] = w; gsz(v[1]))
at(w::Grow) = gsz(w)
msg(w) = try string(Base.invokelatest(at, w)) catch e; sprint(showerror, e) end
a = msg(FX("a")); b = msg(FX("a")); @eval unrelated(x) = x; c = msg(FX("a"))
ok2 = a == b == c && occursin("gsz", a) && msg(FX(1)) == "3"; println(ok2 ? "PASS " : "FAIL ", "a failure nothing mends stays: ", first(replace(a, '\n' => ' '), 160))
@eval gsz(w::FX{String}) = 4
ok3 = msg(FX("a")) == "4" && msg(FX(1)) == "3"; println(ok3 ? "PASS " : "FAIL ", "mended: ", first(replace(msg(FX("a")), '\n' => ' '), 160))
ok && ok2 && ok3 || (println("n304_failed_check_passes: FAILED"); exit(1))
println("n304_failed_check_passes: OK")
