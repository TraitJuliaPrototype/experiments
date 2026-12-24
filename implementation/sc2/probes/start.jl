# start.jl : what a program that prints reaches beside Julia's own start and beside the library's `Start`: the instances of one and not the other
using TraitWorld; const TW = TraitWorld
prints(args::Vector{String}) = (try println("a") catch e; show(e) end; 0)
const sig = Tuple{typeof(prints),Vector{String}}
names(b) = (r = TW.fully_typed_by_type(sig; beside = b); (isfullytyped(r), Set(TW._quick_statements(Any[sig]))))
a = names(Any[]); b = names(Any[Tuple{typeof(Base.reinit_stdio)}])
println(a[1], " ", length(a[2]), "; ", b[1], " ", length(b[2]))
foreach(x -> println("only Julia's: ", first(x, 300)), setdiff(b[2], a[2])); foreach(x -> println("only ours: ", first(x, 300)), setdiff(a[2], b[2]))
