# Which value no build follows can a fully typed package read at an abstract type that is no set (gate n95's second case)?
using TraitWorld
module M
using TraitWorld
@warn_not_fully_typed @trait_module
export viaccall, viafetch
abstract type Shape end
struct Square <: Shape; s::Float64; end
const LAST = Ref{Shape}(Square(0.0))
width(x::Shape) = 1.0
function viaccall(x::Float64)::Float64
    s = ccall(:jl_get_nth_field_checked, Any, (Any, Csize_t), LAST, 0)::Shape   # a foreign call's result
    return width(identity(s)) + x
end
function viafetch(x::Float64)::Float64
    t = Threads.@spawn Square(x)
    s = fetch(t)::Shape                                                          # a task's result
    return width(identity(s)) + x
end
end
println(M.viaccall(1.0), " ", M.viafetch(1.0))
r = check_fully_typed(M; own = true)
for c in r.methods
    println("METHOD ", c.method.name)
    for f in c.faults; println("  FAULT ", f.what); end
    for x in c.rests_on; println("  RESTS ", x); end
end
