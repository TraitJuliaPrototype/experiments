# Gate (finding 511, review of m440; compiler §4.8): a finalizer that runs while the runtime makes the fields of a type asks a
# bound as any other code: `Fi{HT}` raises while `HT` is no member. It fails on m440 1730ae0a5e and on its merge with m368.
#     julia --project=<TraitWorld> n215_finalizer_type_state.jl
# project: TraitWorld
const J = joinpath(Sys.BINDIR, Base.julia_exename()); const D = joinpath(@__DIR__, "..", "m440-review")
b = IOBuffer(); p = run(pipeline(ignorestatus(`$J --startup-file=no --project=$(dirname(Base.active_project())) -t 1,1 $D/fin.jl`); stdout = b, stderr = devnull)); s = String(take!(b)); print(s)
# (a run in which no finalizer ran inside `inst_ftypes` tests nothing)
success(p) && endswith(rstrip(s), "   right") && occursin("inside `inst_ftypes` true", s) || (println("n215_finalizer_type_state: FAILED"); exit(1))
println("n215_finalizer_type_state: OK")
