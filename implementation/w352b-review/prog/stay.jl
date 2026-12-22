# w352b-review (E-786), one task: finding 392 without tasks. E is used before its `@implement` (raises, not kept by the
# library); it is declared; then something infers its operation before the next use at the set. Rule: 7 after the declaration.
using TraitWorld
@trait Early begin
    eop(x::Early)::Int
end
help(x::Early) = 7
evia(x::Early) = eop(x)
sh(f) = try repr(f()) catch e; "raised " * first(replace(sprint(showerror, e), '\n' => ' '), 110) end
struct E{P} <: Early; x::P; end
eop(e::E) = help(e)
@noinline maybe(b, e) = b ? eop(e) : 0
w = ARGS[1]
b1 = w == "nouse" ? "none" : sh(() -> Base.invokelatest(evia, E(1)))
@implement Early E{P} where {P}
mid = w == "none" || w == "nouse" ? "" :
      w == "precompile" ? repr(precompile(eop, (E{Int},))) :
      w == "branch" ? sh(() -> Base.invokelatest(maybe, false, E(1))) :            # compiled, the operation not run
      w == "reflect" ? repr(Base.return_types(eop, (E{Int},))) : error(w)
length(ARGS) > 1 && ccall(:jl_w352r_drop, Cvoid, (Any, Any), E{Int}, Early)   # (probe build: the code left dynamic at the failure ended first)
r = [sh(() -> Base.invokelatest(evia, E(1))) for _ in 1:2]
println("stay: ", join(ARGS, " "), ": before ", first(b1, 60), " | ", mid, " | after ", join(r, " | "), all(==("7"), r) ? "" : "   WRONG")
