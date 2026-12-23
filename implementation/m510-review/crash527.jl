# m510-review: finding 527 where the member's field is a reference: the compiled code reads the other type's bits as a pointer.   crash527.jl  (also on `next`)
using TraitWorld
@trait Q; struct A; v::String; end; struct B; v::Int; end; struct H; u::Union{A,B}; end
@implement Q A
f(h) = (h.u::Q).v
println("a member: ", f(H(A("x")))); println("before: ", try f(H(B(77))) catch e; typeof(e) end)
@implement Q B
println("after `@implement Q B`: "); flush(stdout)
r = f(H(B(77))); println(r === 77 ? "77, right" : "WRONG: a $(typeof(r))")
