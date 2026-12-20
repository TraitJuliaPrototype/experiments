# w316-review (E-680): the review's variants of open issue 316's ways, in a session, each in a process of its own
# (`julia variants.jl <way>`), as ../../w316/prog/ways.jl: what the call returns or raises, the type its code infers, the
# library's answer at the member. `FW{P}` a member of `Grow` by its pattern whose `gsz` returns 1.5 where `Int` is
# declared (its check fails); `GW{P}` one whose check passes. The rule (traits §5.10, §7.7; compiler §7.1, §10.4): every
# use of FW through the trait raises its ImplementError; GW's returns 2.
using TraitWorld
@trait Grow begin
    gsz(x::Grow)::Int
end
@trait Named begin
    nm(x::Named)::Int
end
struct FW{P}; x::P; end
gsz(w::FW) = 1.5
nm(w::FW) = 7
@implement Grow FW{P} where {P}
@implement Named FW{P} where {P}
struct GW{P}; x::P; end
gsz(w::GW) = 2
@implement Grow GW{P} where {P}
# a parametric trait, at a member by its pattern whose result is outside the declared `T`
@trait PGrow{T} begin
    psz(x::PGrow{T})::T
end
struct PF{T}; x::T; end
psz(w::PF) = 1.5
@implement PGrow{T} PF{T} where {T}
# a member whose check passes in one world (GV), one whose method below the body changes later (GU)
struct GV{P}; x::P; end
gsz(w::GV) = 2
@implement Grow GV{P} where {P}
struct GU{P}; x::P; end
ghelp(w) = 2
gsz(w::GU) = ghelp(w)
@implement Grow GU{P} where {P}
# a member whose check fails, then passes once its method is fixed
struct FX{P}; x::P; end
gsz(w::FX) = 1.5
@implement Grow FX{P} where {P}

struct UPlace; g::Union{Nothing, Dynamic{Grow}}; end         # a box in a Union field
struct UPlace2; g::Union{Nothing, Grow}; end                 # a Union field typed by the trait, no box
struct TPlace; t::Tuple{Grow, Int}; end                       # a tuple field typed by the trait

say(xs...) = println("variants: ", xs...)
run1(f, x) = try repr(f(x)) catch e; "raised " * first(replace(sprint(showerror, e), '\n' => ' '), 160) end
rtype(f, T) = try string(Base.return_types(f, T)[1]) catch e; "?" end
answer(T, X = Grow) = let r = get(TraitWorld._CHECKED, (T, X), missing); r === missing ? "none" : r === nothing ? "passed" : "failed" end

closure(n) = (mk = () -> Dynamic{Grow}(FW(n)); gsz(mk()))                       # the box made in a closure
capture(n) = (b = Dynamic{Grow}(FW(n)); g = () -> gsz(b); g())                  # a box captured by a closure
mkclos(n) = () -> Dynamic{Grow}(FW(n))
closany(n) = gsz(Base.inferencebarrier(mkclos(n))())                            # a closure called where its type is not known
ufield(n) = gsz(something(UPlace(Dynamic{Grow}(FW(n))).g))                      # a box in a Union field
utrait(n) = (g = UPlace2(FW(n)).g; g === nothing ? 0 : gsz(g))                  # a member in a Union field typed by the trait
ug(x::Union{Nothing, Grow}) = x === nothing ? 0 : gsz(x)
uarg(n) = ug(FW(n))                                                             # a method at a Union with the trait
tfield(n) = gsz(TPlace((FW(n), 1)).t[1])                                       # a tuple field typed by the trait
both(n) = gsz(Dynamic{All{Grow, Named}}(FW(n)))                                 # a box of an intersection
pbox(n) = psz(Dynamic{PGrow{Int}}(PF(n)))                                       # a box at a parametric trait's member
invk(n) = gsz(invoke(Dynamic{Grow}, Tuple{Any}, FW(n)))                         # the box's constructor by invoke
invkany(n) = gsz(invoke(Dynamic{Grow}, Tuple{Any}, Base.inferencebarrier(FW(n))))
convbox(n) = (v = Dynamic{Grow}[]; push!(v, FW(n)); gsz(v[1]))                  # a box made by convert, into a vector of boxes
goodboxv(n) = gsz(Dynamic{Grow}(GV(n)))
goodboxu(n) = gsz(Dynamic{Grow}(GU(n)))
fixedbox(n) = gsz(Dynamic{Grow}(FX(n)))

function world_redef()            # GV's operation redefined after the box's check passed: refused (traits §5.10)
    r1 = run1(goodboxv, 3)
    e = try @eval(Main, gsz(w::GV) = 2.5); "defined" catch err; "raised " * first(replace(sprint(showerror, err), '\n' => ' '), 120) end
    r2 = run1(x -> Base.invokelatest(goodboxv, x), 3)
    "before " * r1 * "; the redefinition: " * e * "; after: " * r2 * "; typed after " * rtype(goodboxv, (Int,))
end
function world_below()            # GU's method below the body changed after the box's check passed: found after it (T-129)
    r1 = run1(goodboxu, 3)
    e = try @eval(Main, ghelp(w::GU) = 2.5); "defined" catch err; "raised " * first(replace(sprint(showerror, err), '\n' => ' '), 120) end
    r2 = run1(x -> Base.invokelatest(goodboxu, x), 3)
    "before " * r1 * "; the change below: " * e * "; after: " * r2 * "; typed after " * rtype(goodboxu, (Int,))
end
function world_fix()              # FX fails, then its method is fixed: the box works (a check that failed can pass later)
    r1 = run1(fixedbox, 3)
    e = try @eval(Main, gsz(w::FX) = 3); "defined" catch err; "raised " * first(replace(sprint(showerror, err), '\n' => ' '), 120) end
    r2 = run1(x -> Base.invokelatest(fixedbox, x), 3)
    "before " * r1 * "; the fix: " * e * "; after: " * r2 * "; the answer at FX{Int64}: " * answer(FX{Int64})
end

const WAYS = (; closure, capture, closany, ufield, utrait, uarg, tfield, both, pbox, invk, invkany, convbox)
const WORLDS = (; world_redef, world_below, world_fix)
way = Symbol(ARGS[1])
if haskey(WORLDS, way)
    say(way, ": ", WORLDS[way]())
else
    f = WAYS[way]
    say(way, ": rule ImplementError; inferred ", rtype(f, (Int,)), "; ", way, "(3): ", run1(f, 3), "; again: ", run1(f, 3),
        "; the answer at FW{Int64}: ", answer(FW{Int64}), ", at PF{Int64}: ", answer(PF{Int64}, PGrow))
    if get(ENV, "W316_TYPED", "") == "1"
        say(way, " typed: ", first(replace(string(code_typed(f, (Int,); optimize=true)[1]), '\n' => ' ', r"\s+" => ' '), 700))
    end
end
