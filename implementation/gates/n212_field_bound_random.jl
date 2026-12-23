# Gate (finding 440; compiler §4.8): random declarations whose fields name bound types, applied in every state of two
# memberships; the expected answer, the fields and the layout are computed from the declarations and the memberships
# (`../m440/fuzz.jl`). Fails on `next` e3ca681860 at every seed.
#     julia --project=<TraitWorld> n212_field_bound_random.jl
# project: TraitWorld
const J = joinpath(Sys.BINDIR, Base.julia_exename()); const P = dirname(Base.active_project()); const D = joinpath(@__DIR__, "..", "m440")
outs = asyncmap(s -> (b = IOBuffer(); p = run(pipeline(ignorestatus(`$J --startup-file=no --project=$P $D/fuzz.jl $s 12`); stdout = b, stderr = devnull)); (success(p), String(take!(b)))), 1:4; ntasks = 4)
foreach(((ok, s),) -> println(first(rstrip(s), 3000)), outs)
all(((ok, s),) -> ok && endswith(rstrip(s), "right"), outs) || (println("n212_field_bound_random: FAILED"); exit(1))
println("n212_field_bound_random: OK")
