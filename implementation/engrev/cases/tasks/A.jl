"One package alone, no type variable: the results of tasks, collected into a typed vector."
module A
using TraitWorld
@enforce_fully_typed @trait_module
export squares
function squares(v::Vector{Int})::Vector{Int}
    ts = [Threads.@spawn(x * x) for x in v]
    out = Int[]
    for t in ts
        push!(out, fetch(t))
    end
    return out
end
end
