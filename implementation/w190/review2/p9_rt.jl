# Review 2, probe P9: "plain inference's result is a proof of the method's result" (plan §2) where a value is
# decided by inference (facts §2.1's exception). A method compiled by facts asks `return_type` of a helper of
# its module that holds a run-time site. The plain top frame folds the answer from its own inference of the
# helper (which crosses to the facts policy: `Any`); the facts instance asks at run time (compiler §1.4, rule 3),
# and the run-time answer infers the helper plainly (`Int64`).
const CC = Base.Compiler
module Lib
inner(x::Int) = x
inner(x::Float64) = 1
end
module TM
Base.Experimental.@compiler_options facts=true
import ..Lib
struct T; v::Vector{Any}; end
h(t::T) = Lib.inner(t.v[1])
mk(t::T) = Vector{Base.Compiler.return_type(h, Tuple{T})}()
end
m = which(TM.mk, Tuple{TM.T})
mi = Base.specialize_method(m, Tuple{typeof(TM.mk), TM.T}, Core.svec())
# R0's instance: the plain native interpreter's top frame, cached before the method's own code exists
ci = Base.invoke_in_typeinf_world(CC.typeinf_ext, CC.NativeInterpreter(Base.get_world_counter(); facts = false), mi, CC.SOURCE_MODE_NOT_REQUIRED)
println("the plain instance (R0's check instance): flags=0x", string(ci.flags, base = 16), " rettype=", ci.rettype)
println("Base.infer_return_type (today's check):    ", Base.infer_return_type(TM.mk, Tuple{TM.T}))
v = TM.mk(TM.T(Any[1]))
println("the method's own code returns a value of:  ", typeof(v), "   within the plain instance's result: ", v isa ci.rettype)
c = mi.cache
while true
    (c.flags & 0x20) != 0 && println("the facts instance: flags=0x", string(c.flags, base = 16), " rettype=", c.rettype)
    isdefined(c, :next) || break
    global c = c.next
end
