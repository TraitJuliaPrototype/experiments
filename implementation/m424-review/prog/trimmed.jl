# m424-review (E-820): a closed program with bounds that are another parameter, applied where the member holds and where it does not.
module TrimR
using TraitWorld
@trait Q
struct HT; x::Int; end
struct Mem; x::Int; end
@implement Q Mem
struct Col{E,V<:AbstractVector{<:E}}; v::V; end
struct Foo{T<:Q}; v::T; end
@noinline coltype(V::Type) = Col{Q,V}
@noinline direct(x) = try; Col{Q,Vector{typeof(x)}}([x]).v[1].x; catch; -1; end
@noinline viafun(x) = try; coltype(Vector{typeof(x)}); 1; catch; -1; end
@noinline foo(x) = try; Foo{typeof(x)}(x).v.x; catch; -1; end
function (@main)(args)::Cint
    n = length(args) + 5
    println(Core.stdout, "HT: ", direct(HT(n)), " ", viafun(HT(n)), " ", foo(HT(n)), "  Mem: ", direct(Mem(n)), " ", viafun(Mem(n)), " ", foo(Mem(n)))
    return 0
end
end
using .TrimR: main
