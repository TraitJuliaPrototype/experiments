# attype.jl : an operation at the type in `@trait` (traits §4): with a member's own method, a block, `by`, a missing one, a wrong result, a family, a call at a bound, a box; each says what it gives.
using TraitWorld
t(n, f) = println("== ", n, ": ", try repr(Base.invokelatest(f)) catch e; "raises " * first(replace(sprint(showerror, e), "\n" => " "), 330) end)
ev(M, ex) = Core.eval(M, ex)
module A; using TraitWorld
    @trait Unit begin
        unit(::Type{Self})::Self
        size_of(u::Unit)::Int
        named(::Type{Self}, n::Int)::String
    end
    struct M1; x::Int; end; unit(::Type{M1}) = M1(1); size_of(m::M1) = m.x; named(::Type{M1}, n::Int) = "M1 $n"
    struct M2; x::Int; end
    struct M3; x::Int; end; struct M4; x::Int; end; struct M5; x::Int; end
    struct Fam{T}; x::T; end; unit(::Type{Fam{T}}) where {T} = Fam{T}(zero(T)); size_of(m::Fam) = 8; named(::Type{Fam{T}}, n::Int) where {T} = "Fam $T"
    struct Wr; m::M1; end
    dbl(x::T) where {T <: Unit} = size_of(unit(T)) + size_of(x)
    nam(::Type{T}) where {T <: Unit} = named(T, 2)
end
t("own methods", () -> (ev(A, :(@implement Unit M1)); Base.invokelatest(() -> (A.dbl(A.M1(4)), A.nam(A.M1)))))
t("a block", () -> (ev(A, :(@implement Unit M2 begin; unit(::Type{Self}) = M2(7); size_of(m) = m.x; named(T, n) = "M2 $n"; end)); Base.invokelatest(() -> (A.dbl(A.M2(4)), A.nam(A.M2)))))
t("a missing one", () -> ev(A, :(begin; size_of(m::M3) = 1; named(::Type{M3}, n::Int) = ""; end)) === nothing || ev(A, :(@implement Unit M3)))
t("a wrong result", () -> (ev(A, :(begin; unit(::Type{M4}) = 3; size_of(m::M4) = 1; named(::Type{M4}, n::Int) = ""; end)); ev(A, :(@implement Unit M4))))
t("a family", () -> (ev(A, :(@implement Unit Fam{T} where {T <: Real})); Base.invokelatest(() -> (A.dbl(A.Fam(1.5)), A.nam(A.Fam{Int})))))
t("by a field: the result is the field's type, no `Self`", () -> (ev(A, :(@implement Unit Wr by m)); Base.invokelatest(() -> (A.unit(A.Wr), A.size_of(A.Wr(A.M1(3)))))))
t("at a box", () -> Base.invokelatest(() -> A.dbl(Dynamic{A.Unit}(A.M1(2)))))
t("a default at the type", () -> ev(Main, :(module B; using TraitWorld; @trait D begin; d(::Type{Self})::Int = 3; end; end)))
t("no receiver", () -> ev(Main, :(module C; using TraitWorld; @trait D begin; d(::Type{Int})::Int; end; end)))
module E; using TraitWorld
    @trait Named begin; label(::Type{Self})::String; count_of(x::Named)::Int; end
    struct K1; n::Int; end; label(::Type{K1}) = "K1"; count_of(k::K1) = k.n
    struct K2; k::K1; end
    @implement Named K1; @implement Named K2 by k
end
t("by a field, a result that names no `Self`", () -> (E.label(E.K2), E.count_of(E.K2(E.K1(5)))))
t("a later method that widens it", () -> (ev(A, :(unit(::Type{M1}) = Ref{Any}(1)[])); Base.invokelatest(() -> A.dbl(A.M1(1)))))
