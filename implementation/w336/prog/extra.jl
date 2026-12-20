# w336 (E-687): two more places a method's signature types a member by a set: an intersection `All{Grow, Named}` and a
# type value `::Type{T} where T <: Grow`. `FW{P}` is a member of `Grow` (its check fails: `gsz` returns `1.5`) and of
# `Named` (its check passes); `GW{P}` of both (both pass). The rule (traits §5.10; compiler §10.4): a call whose match
# rests on FW's membership in `Grow` raises its `ImplementError`.
#     julia --project=<TraitWorld> extra.jl <way>
using TraitWorld
@trait Grow begin
    gsz(x::Grow)::Int
end
@trait Named begin
    nm(x::Named)::Int
end
struct FW{P}; x::P; end
gsz(w::FW) = 1.5
nm(w::FW) = 1
@implement Grow FW{P} where {P}
@implement Named FW{P} where {P}
struct GW{P}; x::P; end
gsz(w::GW) = 2
nm(w::GW) = 1
@implement Grow GW{P} where {P}
@implement Named GW{P} where {P}
run1(f, x) = try repr(f(x)) catch e; "raised " * first(replace(sprint(showerror, e), '\n' => ' '), 110) end
answer(T, X) = let r = get(TraitWorld._CHECKED, (T, X), missing); r === missing ? "none" : r === nothing ? "passed" : "failed" end
allm(x::All{Grow, Named}) = gsz(x)                     # an intersection
tyv(::Type{T}) where {T <: Grow} = gsz(T(1))           # a type value bounded by the set
allfw(n) = allm(FW(n))
tyfw(n) = tyv(FW{Int})
allgw(n) = allm(GW(n))
tygw(n) = tyv(GW{Int})
const WAYS = (; allfw, tyfw, allgw, tygw)
way = Symbol(ARGS[1])
f = WAYS[way]
println("extra: ", way, "(3): ", run1(f, 3), "; again: ", run1(f, 3), "; the answer at FW{Int64}: Grow ",
        answer(FW{Int64}, Grow), ", Named ", answer(FW{Int64}, Named), "; at GW{Int64}: Grow ", answer(GW{Int64}, Grow))
