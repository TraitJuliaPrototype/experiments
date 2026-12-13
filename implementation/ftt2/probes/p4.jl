# FT-T2 probe P4 (H2): N11's body with an existential argument at the trait (allowed by H1), at a box, in a program's
# check: a verdict, or the stack overflow the review met
using TraitWorld
module P4
using TraitWorld
p(x::Arithmetic) = x * x + one(x)
q(x::Arithmetic) = one(x) * one(x)
main(args::Vector{String}) = (p(Dynamic{Arithmetic}(length(args) + 3)); 0)
mainq(args::Vector{String}) = (q(Dynamic{Arithmetic}(length(args) + 3)); 0)
end
for f in (P4.main, P4.mainq)
    rep = try fully_typed(f, (Vector{String},)) catch e; e end
    println("== ", f, ": ", rep isa Exception ? first(sprint(showerror, rep), 400) : "fully typed " * string(isfullytyped(rep)))
    rep isa Exception || println(first(sprint(show, MIME"text/plain"(), rep), 1200))
end
