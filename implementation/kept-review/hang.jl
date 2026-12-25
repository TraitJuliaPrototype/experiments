# hang.jl <case>: does a question end where a call is limited and the instance it names has no code?
using TraitWorld
module H
f(t, n::Int) = n == 0 ? 0 : f((t,), n - 1)                                   # a tuple that nests
one(args::Vector{String}) = (println(f(1, length(args))); 0)
aux(t::Int, n::Int) = 0
aux(t, n::Int) = n > 5 ? 1 : g(t, n - 1)
g(t, n::Int) = n == 0 ? 0 : n == 3 ? aux(t, n) : g((t,), n - 1)              # the same beside a cycle through a second method
two(args::Vector{String}) = (println(g(1, length(args))); 0)
k(t, n::Int) = n == 0 ? 0 : k(Ref(t), n - 1)
three(args::Vector{String}) = (println(k(1, length(args))); 0)
struct Node{T}; v::Int; t::T; end                                             # a list whose type says its length, built by a function
grow(l, n::Int) = n == 0 ? total(l) : grow(Node(n, l), n - 1)
total(::Nothing) = 0; total(l::Node) = l.v + total(l.t)
four(args::Vector{String}) = (println(grow(nothing, length(args))); 0)
end
f = getglobal(H, Symbol(ARGS[1]))
t = @elapsed r = fully_typed(f, (Vector{String},))
println(ARGS[1], ": answered in ", round(t; digits = 1), " s: ", isfullytyped(r) ? "accepted" : "refused"); flush(stdout)
ccall(:_exit, Cvoid, (Cint,), 0)
