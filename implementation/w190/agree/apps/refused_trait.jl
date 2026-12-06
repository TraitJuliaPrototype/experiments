# a program a build refuses at a trait: a member's serving method that leaves a call to dispatch
using TraitWorld
@trait Sized begin
    size_of(x::Sized)::Int
end
struct Bag; items::Vector{Any}; end
size_of(b::Bag) = sum(i -> length(i)::Int, b.items)
@implement Sized Bag
function (@main)(args::Vector{String})::Cint
    v = Sized[Bag(Any["a", [1, 2]])]
    println(Core.stdout, size_of(v[1]))
    return 0
end
