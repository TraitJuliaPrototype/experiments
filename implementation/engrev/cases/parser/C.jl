module C
using TraitWorld, A
@enforce_fully_typed @trait_module
export go
function go(n::Int)::Float64
    return evaluate("1 + 2*(x - 3)^2", Dict{String,Float64}("x" => 5.0))
end
end
