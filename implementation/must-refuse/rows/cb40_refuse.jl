# CB40 (chk1): a plain assertion on an undeclared call is no assumption
(id = "CB40", way = "a plain assertion on an undeclared call is no assumption", finding = "chk1", expect = :refuse,
 package = raw"""
module N_CB40P
export h, two, of
h(x) = x isa Int ? "a" : x
two(f, x) = f(x)
of(x::Int) = 1
end
module N_CB40
using TraitWorld, ..N_CB40P
@enforce_fully_typed @trait_module
export g
function g(x::K)::K where {K}
    return h(x)::K
end
end
""",
 check = (:holds, raw"""try N_CB40.g(1); true catch; false end"""))
