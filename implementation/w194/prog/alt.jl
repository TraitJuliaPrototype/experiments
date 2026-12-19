# W-194 (the predicate's table, C1 and C2 end to end): a `@nospecializeinfer` recursion whose step calls at one of three
# types of one complexity; a closed build calls each at its own types, which inference did not infer. `main` names
# `alt(::Int, ::Int)`, of a method on no instance of its chain (C1); that instance names the other two, an edge from
# `alt` to `alt` that does not repeat on its chain (C2). The queue follows all three.
@noinline Base.@nospecializeinfer alt(@nospecialize(x), n::Int) =
    n <= 0 ? 0 : alt(x isa Int ? 1.0 : x isa Float64 ? 1.0f0 : 1, n - 1) + 1
function @main(args::Vector{String})::Cint
    println(Core.stdout, alt(length(args), 5))
    return Cint(0)
end
