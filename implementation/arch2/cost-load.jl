# A port's trait layer loaded in a session: without a check, with the library's present check, with the engine (the setting says which of the two).
#     julia cost-load.jl <plain|check> <piece>
using TraitWorld
arm, piece = ARGS
Base.with_logger(() -> include("tier.jl"), Base.CoreLogging.NullLogger())
src = read(joinpath(@__DIR__, piece, "trait.jl"), String)
arm == "plain" && (src = replace(src, "@warn_not_fully_typed @trait_module" => "@trait_module"))
t = @elapsed Base.with_logger(() -> include_string(Main, src, "trait.jl"), Base.CoreLogging.NullLogger())
println("LOAD\t", piece, "\t", arm, "\t", get(ENV, "SETTING", "?"), "\t", round(t, digits = 2), " s")
