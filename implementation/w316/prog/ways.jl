# w316 (open issue 316): the ways a value reaches an operation's call, in a session, each in a process of its own
# (`julia ways.jl <way>`): what the call returns or raises, the type its code infers, and the library's answer at the
# member. `FW{P}` is a member of `Grow` by its pattern whose `gsz` returns a Float64 where `Int` is declared, so its
# check fails; `GW{P}`'s holds. The rule (traits §5.10, §7.7; compiler §7.1): FW's every use through the trait raises
# its ImplementError; GW's box returns 2.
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
struct Place; g::Grow; end
mutable struct MPlace; g::Grow; end
struct QPlace; g::Grow; QPlace(x) = new(x); end                # a field set by an inner constructor that takes any value

say(xs...) = println("ways: ", xs...)
run1(f, x) = try repr(f(x)) catch e; "raised " * first(replace(sprint(showerror, e), '\n' => ' '), 160) end
rtype(f, T) = try string(Base.return_types(f, T)[1]) catch e; "?" end
answer(T) = let r = get(TraitWorld._CHECKED, (T, Grow), missing); r === missing ? "none" : r === nothing ? "passed" : "failed" end

boxed(n) = gsz(Dynamic{Grow}(FW(n)))                          # an explicit box, made where the call is
field(n) = gsz(Place(FW(n)).g)                                # a field typed by the trait, read back
mk(n) = Dynamic{Grow}(FW(n))                                  # the box made in a function of its own ...
@noinline through(d) = gsz(d)                                 # ... and called in another
passed(n) = through(mk(n))
splitw(n) = (p = n > 2 ? Place(FW(n)) : Place(GW(n)); gsz(p.g)) # a split: a value typed by the trait, two members
goodbox(n) = gsz(Dynamic{Grow}(GW(n)))                        # the box at a member whose check passes
mfield(n) = (p = MPlace(GW(n)); p.g = FW(n); gsz(p.g))        # a store into a mutable field typed by the trait
elem(n) = (v = Grow[GW(n)]; v[1] = FW(n); gsz(v[1]))          # a store into a vector typed by the trait
atop(n) = through(Dynamic{Grow}(Base.inferencebarrier(FW(n))))  # the box made at a type the code does not know
qnew(n) = gsz(QPlace(FW(n)).g)                                # the field set by `new` in an inner constructor
rawbox(n) = gsz(Core._new_dynamic(Dynamic{Grow}, FW(n)))     # a box made by `new` alone (Core's own), no constructor

const WAYS = (; boxed, field, passed, splitw, goodbox, mfield, elem, atop, qnew, rawbox)
way = Symbol(ARGS[1])
f = WAYS[way]
say(way, ": rule ", way === :goodbox ? "2" : "ImplementError", "; inferred ", rtype(f, (Int,)), "; ",
    way, "(3): ", run1(f, 3), "; again: ", run1(f, 3), "; the answer at FW{Int64}: ", answer(FW{Int64}),
    ", at GW{Int64}: ", answer(GW{Int64}))
if get(ENV, "W316_TYPED", "") == "1"
    say(way, " typed: ", first(replace(string(code_typed(f, (Int,); optimize=true)[1]), '\n' => ' ', r"\s+" => ' '), 900))
end
