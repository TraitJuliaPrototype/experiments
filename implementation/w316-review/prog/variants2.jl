# w316-review (E-680): the second round of variants, after the first (prog/variants.jl): the box's constructor at
# dispatch after a box of another member (whether the method cache's entry for the constructor, `@nospecialize x`, serves
# the next member without a miss), a box made at an abstract argument type that is no set, and the positions a method's
# signature names the set in beside a plain one (a type variable, a vararg, a vector's element, a keyword method).
# `julia variants2.jl <way>`, each in a process of its own; the rule: FW's every use through the trait raises its
# ImplementError, GW's returns 2.
using TraitWorld
@trait Grow begin
    gsz(x::Grow)::Int
end
abstract type Thing end
struct FW{P} <: Thing; x::P; end
gsz(w::FW) = 1.5
@implement Grow FW{P} where {P}
struct GW{P} <: Thing; x::P; end
gsz(w::GW) = 2
@implement Grow GW{P} where {P}

say(xs...) = println("variants2: ", xs...)
run1(f, x) = try repr(f(x)) catch e; "raised " * first(replace(sprint(showerror, e), '\n' => ' '), 110) end
rtype(f, T) = try string(Base.return_types(f, T)[1]) catch e; "?" end
answer(T) = let r = get(TraitWorld._CHECKED, (T, Grow), missing); r === missing ? "none" : r === nothing ? "passed" : "failed" end

@noinline through(d) = gsz(d)
dynbox(x) = Dynamic{Grow}(Base.inferencebarrier(x))                     # the constructor called at a type not known
seq(n) = (through(dynbox(GW(n))), through(dynbox(FW(n))))                  # a GW box made by dispatch, then an FW box
firstfw(n) = run1(m -> through(dynbox(FW(m))), n)
seq2(n) = (firstfw(n), through(dynbox(GW(n))), firstfw(n))                # FW first, then GW, then FW again
mkabs(x::Thing) = Dynamic{Grow}(x)                                         # a box made at an abstract type that is no set
absbox(n) = through(mkabs(Base.inferencebarrier(FW(n))::Thing))
tv(x::T) where {T <: Grow} = gsz(x)
tvar(n) = tv(FW(n))                                                        # a method at a type variable bounded by the set
va(xs::Grow...) = gsz(xs[1])
varg(n) = va(FW(n), GW(n))                                                 # a vararg at the set
vecel(v::Vector{<:Grow}) = gsz(v[1])
vecw(n) = vecel([FW(n)])                                                    # a vector whose element type is a member
kwm(x::Grow; k = 1) = gsz(x) + k
kw(n) = kwm(FW(n); k = 2)                                                  # a keyword method at the set

const WAYS = (; seq, seq2, absbox, tvar, varg, vecw, kw)
way = Symbol(ARGS[1])
f = WAYS[way]
say(way, ": inferred ", rtype(f, (Int,)), "; ", way, "(3): ", run1(f, 3), "; again: ", run1(f, 3),
    "; the answer at FW{Int64}: ", answer(FW{Int64}), ", at GW{Int64}: ", answer(GW{Int64}))
