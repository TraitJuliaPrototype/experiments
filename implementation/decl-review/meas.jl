# meas.jl: the project's own number package (../comp/typed/Uncertain) beside a Float64, through a checked generic function
using TraitWorld; const TW = TraitWorld; const B = TW.Bounds
include(joinpath(@__DIR__, "..", "comp", "typed", "Uncertain", "src", "Uncertain.jl"))
module A
using TraitWorld
@enforce_fully_typed @trait_module
export half
function half(x::T)::T where {T <: FloatLike}
    return 0.5 * x
end
end
module U
using TraitWorld, ..Uncertain, ..A
@enforce_fully_typed @trait_module
export go64, go32
go64()::Measurement{Float64} = half(Measurement{Float64}(1.0, 0.1))
go32()::Measurement{Float32} = half(Measurement{Float32}(1.0f0, 0.1f0))
end
for (n, f) in (("Float64", U.go64), ("Float32", U.go32)); println("RUN ", n, " ", try repr(f()) catch e; "RAISES " * first(sprint(showerror, e), 200) end); end
for M in (Uncertain, A, U); r = check_bounds(M); println("CHECK ", M, " ", all(v -> v.verdict === :pass, r.verdicts) ? "all pass" : "not all pass"); end
