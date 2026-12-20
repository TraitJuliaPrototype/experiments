using TraitWorld
module H
using TraitWorld
@trait_module
helper(x::Int) = "i"
function pickh(x::T)::T where {T}
    return applicable(helper, x) ? helper(x) : x
end
end
println(Base.code_lowered(H.pickh)[1])
println(applicable === Core.applicable, " ", typeof(applicable))
