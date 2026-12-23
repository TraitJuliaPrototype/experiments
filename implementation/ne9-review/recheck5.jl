# the recheck of 4cdd2d5 (E-840): finding 456: another package's function that no check read, reached otherwise than by a call.
module PlainO
export some
some(x) = (Base.inferencebarrier(x > 5 ? "a" : 1) + 1; nothing)
struct Q; end
(q::Q)(x) = some(x)
export Q
end
A[] = ""
E1(ex) = "function e(x::Int)::Int\n    $ex\n    return 0\nend"
o(n, ex; pre = "") = c("o-" * n, :refuse, "using ..PlainO\n$pre\n" * E1(ex), "e(1)")
o("call", "some(9)"); o("invoke", "invoke(some, Tuple{Any}, 9)"); o("latest", "Base.invokelatest(some, 9)"); o("map", "map(some, [9])"); o("foreach", "foreach(some, (9,))"); o("dot", "some.([9])"); o("tuple", "map(some, (9,))")
o("ntuple", "ntuple(i -> some(9), 2)"); o("callable", "Q()(9)"); o("invoke-callable", "invoke(Q(), Tuple{Any}, 9)"); o("invoke-method", "invoke(some, M, 9)"; pre = "const M = which(some, Tuple{Any})"); o("wrap", "w(some)"; pre = "w(f) = f(9)"); o("macro", "Base.@invoke some(9::Any)")
