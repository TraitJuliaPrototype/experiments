# finding 1003: the report's note "settled at a pirate's method" is missing here in a fresh process, by a check that keeps code (SIDE=keep) and by one from nothing (never). `kept.sh` has it where the answer rests on an image
using TraitWorld, TraitTables
const TW = TraitWorld; include(joinpath(@__DIR__, "..", "..", "kept", "sides.jl"))
Base.string(s::String, n::Int) = string(Base.inferencebarrier(1) + 1)
const S = Tuple{typeof(TraitTables.TableCore.celltypetext), Compiled{Vector{Union{Missing, Float64}}}}
for k in 1:3
    Base.invokelatest() do
        before_question(); r = TW.fully_typed_by_type(S); t = said(r)
        println("NOTE side ", NEVER ? "never" : "keep", " question ", k, ": ", isfullytyped(r) ? "accepted" : "refused", ", a pirate's method named: ", occursin("pirate's method", t))
    end
end
