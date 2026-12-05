using TraitWorld
module RM
using TraitWorld
@trait A
@trait B
struct S2 end
@implement A S2
@implement B S2
end
mk = getglobal(RM, Symbol("#implement#"))
println(Base.invokelatest(<:, RM.S2, RM.A), Base.invokelatest(<:, RM.S2, RM.B))
m = only(m for m in methods(mk) if m.sig.parameters[2] == Type{RM.A})
Base.delete_method(m)
println(Base.invokelatest(<:, RM.S2, RM.A), Base.invokelatest(<:, RM.S2, RM.B))
