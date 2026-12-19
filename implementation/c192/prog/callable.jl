# C-192 (E-614, q2; gate n118): a function known only as `Core.Callable{Tuple{Float64}, Float64}` whose body has two
# returns, 1 (outside `Float64`) and 2.0. A session checks the call's result as a box's call does (`TypeError`, compiler
# §7.4); a closed build branches over the signature's members (§7.6) and must check it the same way. With one argument
# the closure takes the branch that returns 1.
const CF = Core.Callable{Tuple{Float64}, Float64}
function @main(args::Vector{String})::Cint
    v = CF[x -> x > 0 ? 1 : 2.0]
    r = v[1](Float64(length(args)))
    println(Core.stdout, "call returned ", r, " (", typeof(r), ")")
    return Cint(0)
end
