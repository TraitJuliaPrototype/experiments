# project: TraitWorld
# Gate n179 (finding 392; traits §5.2, compiler §10.4): a member used before its `@implement` fails, and passes once it is declared,
# whatever was compiled between the declaration and its next use at the set.
using TraitWorld
@trait Early begin
    eop(x::Early)::Int
end
help(x::Early) = 7
evia(x::Early) = eop(x)
struct E{P} <: Early; x::P; end
eop(e::E) = help(e)
maybe(b, e) = b ? eop(e) : 0
u() = try; Base.invokelatest(evia, E(1)); catch e; e; end
u() isa ImplementError || error("n179: used before its declaration")
@implement Early E{P} where {P}
Base.invokelatest(maybe, false, E(1))          # compiles the operation; runs nothing at the set
r = [u(), u()]
r == [7, 7] || error("n179_declared_after_a_failure: ", first(sprint(showerror, r[1]), 160))
println("n179_declared_after_a_failure: OK")
