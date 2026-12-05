module RM
using TraitWorld
__revise_mode__ = :eval
@trait A
@trait B
struct S1 end
struct S2 end
@implement B S2
end
