# w352b-review (E-789), one task: 392 at one remove. B, declared, is checked while its operation uses E, a member by its
# definition that has no `@implement` yet; then E is declared. Rule: 7 after the declaration. `nouse`: B not used before.
using TraitWorld
@trait Early begin
    eop(x::Early)::Int
end
@trait Outer begin
    oop(x::Outer)::Int
end
via(x::Outer) = oop(x)
evia(x::Early) = eop(x)
sh(f) = try repr(f()) catch e; "raised " * first(replace(sprint(showerror, e), '\n' => ' '), 150) end
struct E{P} <: Early; x::P; end
eop(e::E) = 7
struct B{P} <: Outer; x::P; end
oop(b::B) = evia(E(b.x))
@implement Outer B{P} where {P}
b1 = ARGS[1] == "nouse" ? "none" : sh(() -> Base.invokelatest(via, B(1)))
@implement Early E{P} where {P}
r = [sh(() -> Base.invokelatest(via, B(1))) for _ in 1:2]
println("dep: ", ARGS[1], ": before ", b1, " | after ", join(r, " | "), all(==("7"), r) ? "" : "   WRONG")
