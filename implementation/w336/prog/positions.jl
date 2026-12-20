# w336 (open issues 336, 337; E-687): the ways a member reaches a method at the set through a composite position of the
# method's signature, in a session. `FW{P}` is a member of `Grow` by its pattern whose `gsz` returns `1.5` where
# `gsz(x::Grow)::Int` is declared, so its check fails; `GW{P}`'s returns `2` and holds. The rule (traits §5.10, §16;
# compiler §7.1, §10.4): every use of FW's membership raises its `ImplementError`; GW's returns 2.
#     julia --project=<TraitWorld> positions.jl <way>        (W336_TYPED=1 prints the caller's optimized code)
# Each way in a process of its own; "again" is the second call in the same process.
using TraitWorld
@trait Grow begin
    gsz(x::Grow)::Int
end
struct FW{P}; x::P; end
gsz(w::FW) = 1.5
@implement Grow FW{P} where {P}
struct GW{P}; x::P; end
gsz(w::GW) = 2
@implement Grow GW{P} where {P}

say(xs...) = println("positions: ", xs...)
run1(f, x) = try repr(f(x)) catch e; "raised " * first(replace(sprint(showerror, e), '\n' => ' '), 110) end
rtype(f, T) = try string(Base.return_types(f, T)[1]) catch e; "?" end
answer(T) = let r = get(TraitWorld._CHECKED, (T, Grow), missing); r === missing ? "none" : r === nothing ? "passed" : "failed" end
flat(c) = first(replace(string(c), '\n' => ' ', r"\s+" => ' '), 400)

# the composite positions
ug(x::Union{Nothing, Grow}) = x === nothing ? 0 : gsz(x)                    # a Union argument
struct UPlace; g::Union{Nothing, Grow}; end                                 # a Union field, its default constructor
struct TPlace; t::Tuple{Grow, Int}; end                                     # a Tuple field
vecel(v::Vector{<:Grow}) = gsz(v[1])                                        # a type parameter
nestel(v::Vector{<:Tuple{Grow, Int}}) = gsz(v[1][1])                        # a nested parameter
va(xs::Grow...) = gsz(xs[1])                                                # a vararg
vl(xs::Grow...) = gsz(xs[end])                                              # a vararg, its last argument
nsp(@nospecialize(x::Grow)) = gsz(x)                                        # @nospecialize at the set
pp(x::Grow, y) = gsz(x)                                                     # a plain position beside the set's
tv(x::T) where {T <: Grow} = gsz(x)                                         # a type variable bounded by the set (no composite)

uarg(n) = ug(FW(n))
ufield(n) = let p = UPlace(FW(n)); p.g === nothing ? 0 : gsz(p.g) end
tfield(n) = gsz(TPlace((FW(n), 1)).t[1])
vecw(n) = vecel([FW(n)])
nested(n) = nestel([(FW(n), 1)])
vafw(n) = va(FW(n), GW(n))
vagw(n) = va(GW(n), FW(n))
nspw(n) = nsp(FW(n))
# a vararg reached by dynamic calls only: GW's call first, which caches its entry, then a call with FW in its tail
vldyn(n) = (Base.invokelatest(vl, GW(n), GW(n)); Base.invokelatest(vl, GW(n), FW(n)))
# a call inferred by reflection (no compile, so no queue drained), then the same call made by dispatch: whether the method
# cache's entry that inference's matching made serves the dynamic call at a member whose check has not run
tvdyn(n) = (Base.return_types(tv, (FW{Int},)); Base.invokelatest(tv, FW(n)))
vecdyn(n) = (Base.return_types(vecel, (Vector{FW{Int}},)); Base.invokelatest(vecel, [FW(n)]))
# the failed call again after a call at a passing member that Julia's cache serves at the same wider entry
vagwthen(n) = (try vagw(n) catch; end; va(GW(n), GW(n)); vagw(n))
vlthen(n) = (try vl(GW(n), FW(n)) catch; end; vl(GW(n), GW(n)); vl(GW(n), FW(n)))
# the controls: GW (the check passes) through every way; FW at a plain position, which the match does not type by the set
good(n) = (ug(GW(n)), let p = UPlace(GW(n)); p.g === nothing ? 0 : gsz(p.g) end, gsz(TPlace((GW(n), 1)).t[1]),
           vecel([GW(n)]), nestel([(GW(n), 1)]), va(GW(n), GW(n)), nsp(GW(n)))
plainpos(n) = pp(GW(n), [FW(n)])

const WAYS = (; uarg, ufield, tfield, vecw, nested, vafw, vagw, nspw, vldyn, tvdyn, vecdyn, vagwthen, vlthen, good, plainpos)
way = Symbol(ARGS[1])
f = WAYS[way]
say(way, ": inferred ", rtype(f, (Int,)), "; ", way, "(3): ", run1(f, 3), "; again: ", run1(f, 3),
    "; the answer at FW{Int64}: ", answer(FW{Int64}), ", at GW{Int64}: ", answer(GW{Int64}))
if get(ENV, "W336_TYPED", "") == "1"
    ci = code_typed(f, (Int,))[1]
    isbuiltin(g) = g isa GlobalRef && isdefined(g.mod, g.name) && getglobal(g.mod, g.name) isa Core.Builtin
    calls = count(st -> Meta.isexpr(st, :call) && !isbuiltin(st.args[1]), ci[1].code)
    say(way, " code: ", length(ci[1].code), " statements, ", calls, " dynamic calls, returns ", ci[2])
    say(way, " typed: ", flat(ci))
end
