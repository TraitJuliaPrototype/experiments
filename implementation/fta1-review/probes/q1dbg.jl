# FT-A1 review, probe Q1's diagnostic: why QH's code from its image is not live after its load (worlds n:0). The
# invalidation log of the load names what the validation of its edges refused.
push!(LOAD_PATH, joinpath(@__DIR__, "pkgs"))
using Traits
@eval using QA
log = ccall(:jl_debug_method_invalidation, Any, (Cint,), 1)
@eval using QH
ccall(:jl_debug_method_invalidation, Any, (Cint,), 0)
println("Q1dbg invalidation log at QH's load: ", length(log), " items")
for x in log
    println("    ", x isa Core.CodeInstance ? "CodeInstance " * string(x.def) : x isa Core.MethodInstance ? "MethodInstance " * string(x) : x)
end
mi = Base.invokelatest(Base.method_instance, QH.h, (QA.RX,))
ci = mi.cache
println("Q1dbg h@RX: worlds ", Int(ci.min_world), ":", Int(ci.max_world), " edges ", ci.edges, " flags ", ci.flags)
