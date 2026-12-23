# CB52 (chk1): a written loop over `iterate`
(id = "CB52", way = "a written loop over `iterate`", finding = "chk1", expect = :pass,
 package = raw"""
module N_CB52
using TraitWorld
@enforce_fully_typed @trait_module
export g
function g(v::Vector{K})::Int where {K}
    n = 0
    y = iterate(v)
    while y !== nothing
        x, s = y
        n += 1
        y = iterate(v, s)
    end
    return n
end
end
""",
 check = (:holds, raw"""try N_CB52.g([1]); true catch; false end"""))
