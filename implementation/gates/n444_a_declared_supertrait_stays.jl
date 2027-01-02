# project: TraitWorld
# Gate (traits §5.13; E-1032, finding 1249): what a declaration gave, `@trait Y <: X`, no `delete_membership` ends, also after an `@implement` that says it again. A membership
# that an `@implement` alone gave is taken back.
using TraitWorld
refused(X, S) = try delete_membership(X, S); "taken back" catch e; e isa ImplementError && occursin("its declaration", sprint(showerror, e)) ? "refused" : sprint(showerror, e) end
@trait A begin; end
@trait B <: A begin; end
@trait P{T} begin; end
@trait Q{T} <: P{T} begin; end
@trait R <: P{Int} begin; end
@trait C begin; end
struct W{T<:A} end
struct M end
@implement B M
held() = (B <: A, M <: A, W{B} isa Type, W{M} isa Type, Q{Int} <: P{Int}, Q{String} <: P{String}, (Q{T} where T<:Real) <: (P{T} where T<:Real), R <: P{Int})
all_held(n) = @assert all(Base.invokelatest(held)) "$n: $(Base.invokelatest(held))"
all_held("declared")
for (X, S) in ((A, B), (P, Q{T} where T), (P, R), (P{Int}, R))
    @assert refused(X, S) == "refused" "$S in $X: $(refused(X, S))"
end
all_held("after the refusals")
@implement A B                                                      # said again
@assert refused(A, B) == "refused" refused(A, B)
all_held("said again")
@implement C B                                                      # not the declaration's
@assert B <: C && M <: C && refused(C, B) == "taken back" && !Base.invokelatest(<:, B, C)
@assert refused(A, M) != "taken back" && M <: A                     # M is in A by way of B
all_held("at the end")
println("n444_a_declared_supertrait_stays: OK")
