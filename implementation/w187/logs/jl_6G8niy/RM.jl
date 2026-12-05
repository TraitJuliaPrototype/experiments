module RM
using TraitWorld
@trait A
@trait B
struct S1 end
struct S2 end
@implement B S2
end
