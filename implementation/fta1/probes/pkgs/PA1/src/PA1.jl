# Probe 1 as images (the Fable review of the architecture §4.1): the owner of the set OldY and of the function d.
module PA1
using TraitWorld
@trait OldY
d(::OldY) = :set
d(::Any) = 0
end
