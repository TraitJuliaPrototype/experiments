# any-parameter.jl: the package check calls the concrete type `Tab{Any}` an abstract type that is no trait (finding 755)
using TraitWorld
module M
using TraitWorld
@trait_module
export Tab, make
struct Tab{S}; names::Vector{String}; end
make(names::Vector{String}) = Tab{Any}(names)
end
println(isconcretetype(M.Tab{Any}))
show(stdout, MIME"text/plain"(), check_fully_typed(M; own = true)); println()
