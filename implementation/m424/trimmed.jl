# m424 (E-792): a closed program in which the memberships are final: an application whose bound fails, in a `try` and at
# the end of the program, one that holds, an `invoke` outside its signature and a composite assertion.
module TrimM424
using TraitWorld
@trait Q
struct HT; x::Int; end
struct Mem; x::Int; end
@implement Q Mem
struct Foo{T<:Q}; v::T; end
struct FooV{T<:Vector{<:Q}}; v::T; end
h(x) = 1; h(x::Q) = 2
@noinline tried(x) = try; Foo{typeof(x)}(x); "made"; catch; "raises"; end
@noinline nested(x) = try; FooV{Vector{typeof(x)}}([x]); "made"; catch; "raises"; end
@noinline inv(x) = try; invoke(h, Tuple{Q}, x) == 2 ? "two" : "one"; catch; "raises"; end
@noinline both(x) = try; (x, 1)::Tuple{Q,Int}; "asserted"; catch; "raises"; end
@noinline made(x) = Foo{typeof(x)}(x).v.x
function (@main)(args)::Cint
    n = length(args)
    println(Core.stdout, "HT: ", tried(HT(n)), " ", nested(HT(n)), " ", inv(HT(n)), " ", both(HT(n)))
    println(Core.stdout, "Mem: ", tried(Mem(n)), " ", nested(Mem(n)), " ", inv(Mem(n)), " ", both(Mem(n)), " ", made(Mem(n + 7)))
    return 0
end
end
using .TrimM424: main
