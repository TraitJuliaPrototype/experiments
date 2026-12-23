module NPWhole
using TraitWorld, NPOwner
g(::Number) = :number
g(::Union{Int,Shape}) = :union
end
