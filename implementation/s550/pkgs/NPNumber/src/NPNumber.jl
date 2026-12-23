module NPNumber
using TraitWorld, NPOwner
NPOwner.area(::Number) = :number
NPOwner.area(::Shape, ::Int) = :shape
end
