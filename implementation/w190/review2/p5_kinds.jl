# Review 2, probe P5: what the runtime's list (compiler §10.2) holds after a constant's redefinition, a
# deletion and a definition, for code compiled by facts in the deep class (the class the list keeps today;
# R1 adds the class of check instances to the same list).
module TM2
Base.Experimental.@compiler_options facts=true
const K = 1
f(x::Int) = x + K
g(x::Int) = 1
h(x::Int) = g(x)
p(x::Int) = 2
q(x::Int) = p(x)
end
flags(f, tt) = (mi = Base.specialize_method(which(f, tt), Tuple{typeof(f), tt.parameters...}, Core.svec()); ci = mi.cache; "0x" * string(ci.flags, base = 16))
TM2.f(1); TM2.h(1); TM2.q(1)
println("flags f ", flags(TM2.f, Tuple{Int}), "  h ", flags(TM2.h, Tuple{Int}), "  q ", flags(TM2.q, Tuple{Int}), "  (0x10 deep G2, 0x20 facts)")
ccall(:jl_set_deep_endings, Cint, (Cint,), 1)
ccall(:jl_take_deep_endings, Any, ())
show_list(label) = begin
    es = ccall(:jl_take_deep_endings, Any, ())
    if es isa Vector{Any}
        for i in 1:3:length(es)-2
            println("  ", label, ": kind=", repr(es[i]), " cause=", es[i+1] isa Method ? "Method $(es[i+1].name)" : repr(es[i+1]), " code=", es[i+2].def.def.name)
        end
    else
        println("  ", label, ": nothing in the list")
    end
end
@eval TM2 const K = 2
show_list("after `const K = 2`")
Base.delete_method(which(TM2.g, Tuple{Int}))
show_list("after delete_method(g)")
@eval TM2 p(x::Int) = "s"
show_list("after p(::Int) redefined")
