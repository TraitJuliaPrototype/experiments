# C-192 q4 (E-614, E-615): the phi scan's report (every site) of the build's check of q3's four programs and of q2's
# `PCall`, to tell the sites of the inliner's declared-result path from any other.
#     julia --project=<TraitWorld> q4_scan_kinds.jl
include(joinpath(@__DIR__, "q3_check_kinds.jl"))
const CF4 = Core.Callable{Tuple{Float64}, Float64}
module PCall4
main(args::Vector{String}) = (v = Main.CF4[x -> x > 0 ? 1 : 2.0]; v[1](Float64(length(args))))
end
for M in (Inst3, Prop3, Semi3, Disj3, PCall4)
    mainf = getglobal(M, :main)
    mi = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(mainf), Vector{String}}, 1, Base.get_world_counter()))::Core.MethodMatch)
    PhiScan.scan_check(Any[mi]; label = string(nameof(M)))
end
PhiScan.report()
println("q4: done")
