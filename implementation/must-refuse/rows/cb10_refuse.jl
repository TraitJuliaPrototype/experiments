# CB10 (chk1): a closure over an open value given to a task
(id = "CB10", way = "a closure over an open value given to a task", finding = "chk1", expect = :refuse,
 package = raw"""
module N_CB10
using TraitWorld
@enforce_fully_typed @trait_module
export g
function g(x::K)::Task where {K}
    return Task(() -> nosuch(x))
end
end
""",
 check = (:holds, raw"""try N_CB10.g(1) |> schedule |> fetch; true catch; false end"""))
