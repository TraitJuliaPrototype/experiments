# On top of Cm384r's image: new instances of its methods, with callers compiled here, of all four kinds.
module Dm384r
using Cm384r; const C = Cm384r
struct B{i} end
for k in 1:C.NF
    f = getfield(C, Symbol(:f, k)); isodd(k) && C.inst(f, B{k}); k % 3 == 0 && C.inst(f, Union{B{k},Symbol}); k % 5 == 0 && C.inst(f, Tuple{C.S,B{k}})
end
for k in 1:C.NG
    g = getfield(C, Symbol(:g, k)); d = Symbol(:d, k); e = Symbol(:e, k)
    @eval $d(x::B{1}) = $g(x) + 0; @eval $e(v::Vector{Tuple{Union{B{1},Nothing},Int}}) = $g(v[1]) + 0
    precompile(getfield(@__MODULE__, d), (B{1},)); precompile(getfield(@__MODULE__, e), (Vector{Tuple{Union{B{1},Nothing},Int}},))
    C.inst(g, Tuple{C.S,B{1}})
end
own(x) = 1; C.inst(own, C.S); C.inst(own, Union{Int8,Int16}); C.inst(own, Int)
end
