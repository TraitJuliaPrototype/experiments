# endsb.jl : ends.jl in a process that writes an output (`--output-o x --trim=safe`), as a build's; ENDS_ARGS holds ends.jl's arguments. It exits before the output is written.
Sys.__init__(); Base.init_depot_path(); Base.init_load_path(); Base.init_active_project()
append!(empty!(ARGS), split(ENV["ENDS_ARGS"])); @eval using TraitWorld
include("ends.jl"); flush(stdout); ccall(:_exit, Cvoid, (Cint,), 0)
