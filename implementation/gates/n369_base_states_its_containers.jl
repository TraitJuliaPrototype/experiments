# Gate (findings 1038, 1049; stage own): what Base states of its own containers, and what follows from whose methods a call can run, settle code at an
# open value without reading Julia's: a value stored is converted where the types say it can be, a tuple taken apart is the builtin, a
# comprehension's code is read at an item, a method of the module's own type is the module's. Each right program passes and each wrong one is refused. The programs: ../own/probes/rows.jl.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n369_base_states_its_containers.jl
const D = abspath(joinpath(@__DIR__, ".."))
c = `$(joinpath(Sys.BINDIR, Base.julia_exename())) --startup-file=no --project=$(dirname(Base.active_project())) $D/own/probes/rows.jl`
ok = success(run(pipeline(ignorestatus(c); stderr = devnull)))
println("n369: ", ok ? "OK" : "FAILED"); exit(ok ? 0 : 1)
