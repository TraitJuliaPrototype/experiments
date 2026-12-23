module NPUnion
using TraitWorld, NPOwner
NPOwner.area(::Union{Int,Shape}) = :union
NPOwner.area(::Union{Ring,Shape}, ::Int) = :union
end
