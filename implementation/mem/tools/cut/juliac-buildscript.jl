# the control of README §13: a build with this part of the rule cut out, "an object made at a type that is not concrete belongs to the frame that makes it".
# DRIVER=<this file> trim.jl; the programs of escape.jl must fail with it
@eval Base.Compiler forgotten_objects!(r::ForgottenReader, @nospecialize(O), how::Symbol, @nospecialize(at = forgotten_key(r.result))) =
    closed_keeps_type(O) || how === :made ? O : forgotten_site!(r, WideField(O, nothing, how, at), 0, O)
include(joinpath(ENV["MEM_TREE"], "test", "trimming", "juliac-buildscript.jl"))
unsafe_store!(cglobal(:jl_typeinf_world, UInt), Base.get_world_counter())
