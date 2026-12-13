# The Opus review of FT-T2, probe R1: attacks on the stand-in as a member (T-199's fix), the hierarchy's members, choice 8.
# Each case prints what the stage does; the review (writeup/reviews/2026-12-13-ftt2.md, §5) reads them.
using TraitWorld
const TW = TraitWorld
function defmod(src)
    try
        Core.eval(Main, Meta.parse(src)); println("  defines"); true
    catch e
        println("  refused: ", first(replace(sprint(showerror, e), "\n" => " | "), 900)); false
    end
end
run(f) = try repr(Base.invokelatest(f)) catch e; string("raises ", typeof(e), ": ", first(sprint(showerror, e), 200)) end
progcheck(P) = try
    r = Base.invokelatest(fully_typed, Base.invokelatest(getglobal, P, :main), (Vector{String},))
    string("isfullytyped = ", isfullytyped(r))
catch e
    string("check raises ", typeof(e))
end

println("== memberships")
@show Dynamic{Arithmetic} <: Arithmetic Dynamic{IntegerLike} <: IntegerLike Dynamic{Ordered} <: Ordered
@show Bool <: IntegerLike BigInt <: Bounded Rational{Int} <: Base.Equatable Complex{Int} <: Base.Equatable Rational{Int} <: Ordered
@show Float64 <: Bounded UInt8 <: Bounded Rational{Bool} <: Arithmetic

println("== R1: T <: Arithmetic bound at the box (a member by the kept form's membership)")
if defmod("""module R1P
using TraitWorld
@enforce_fully_typed @trait_module surface = TraitBase
export poly
function poly(x::T)::T where {T <: Arithmetic}
    return x * x + one(x)
end
end""")
    defmod("""module R1Prog
using ..R1P, TraitWorld
main(args::Vector{String}) = poly(Dynamic{Arithmetic}(length(args) + 3))
end""")
    println("  program: ", progcheck(R1Prog))
    println("  run: ", run(() -> R1Prog.main(String[])))
end

println("== R2: T <: IntegerLike bound at the box, both boxes holding one type")
if defmod("""module R2P
using TraitWorld
@enforce_fully_typed @trait_module surface = TraitBase
export addi
function addi(a::T, b::T)::T where {T <: IntegerLike}
    return a + b
end
end""")
    defmod("""module R2Prog
using ..R2P, TraitWorld
struct Hold
    x::Dynamic{IntegerLike}
end
main(args::Vector{String}) = Int(addi(Hold(Int8(1)).x, Hold(Int8(length(args))).x))
end""")
    println("  program: ", progcheck(R2Prog))
    println("  run: ", run(() -> R2Prog.main(String[])))
end

println("== R3: T <: Ordered bound at the box, the boxes holding two members (a package's and Int)")
if defmod("""module R3Ver
using TraitWorld
export Ver
struct Ver
    v::Int
end
Base.isless(a::Ver, b::Ver) = isless(a.v, b.v)
Base.isequal(a::Ver, b::Ver) = a.v == b.v
@implement Base.Order.Ordered Ver
end""") && defmod("""module R3P
using TraitWorld
@enforce_fully_typed @trait_module surface = TraitBase
export ordd
function ordd(a::T, b::T)::T where {T <: Ordered}
    return isless(a, b) ? b : a
end
end""")
    println("  Ver(1) a member: ", run(() -> Main.R3Ver.Ver <: Ordered))
    println("  ordd(Ver(1), Ver(2)): ", run(() -> R3P.ordd(R3Ver.Ver(1), R3Ver.Ver(2))))
    defmod("""module R3Prog
using ..R3P, ..R3Ver, TraitWorld
const B = Dynamic{Ordered}
main(args::Vector{String}) = (ordd(B(Ver(1)), B(length(args))); 0)
end""")
    println("  program: ", progcheck(R3Prog))
    println("  run: ", run(() -> R3Prog.main(String[])))
end

println("== R4: an owner-only helper with a method at Int only, called at T <: IntegerLike (must refuse)")
defmod("""module R4P
using TraitWorld
@enforce_fully_typed @trait_module surface = TraitBase
export r4
helper(x::Int) = x
function r4(a::T)::Int where {T <: IntegerLike}
    return helper(a)
end
end""")

println("== R5: the package's own function, a method at the set and a more specific one at Int (must refuse)")
defmod("""module R5P
using TraitWorld
@enforce_fully_typed @trait_module surface = TraitBase
export r5
gg(x::Arithmetic) = 1
gg(x::Int) = "s"
function r5(a::T)::Int where {T <: Arithmetic}
    return gg(a) + 1
end
end""")

println("== R6: an isa branch at T <: IntegerLike whose Int branch returns no T (must refuse)")
defmod("""module R6P
using TraitWorld
@enforce_fully_typed @trait_module surface = TraitBase
export r6
function r6(a::T)::T where {T <: IntegerLike}
    a isa Int && return Int8(1)
    return a
end
end""")

println("== R7: a member whose + returns another type (must refuse at the membership)")
defmod("""module R7W
using TraitWorld
export W7
struct W7; v::Int; end
Base.:+(a::W7, b::W7) = a.v + b.v
Base.:-(a::W7, b::W7) = W7(a.v - b.v)
Base.:*(a::W7, b::W7) = W7(a.v * b.v)
Base.zero(::W7) = W7(0)
Base.one(::W7) = W7(1)
Base.oftype(::W7, n::Int) = W7(n)
@implement Base.Arithmetic W7
end""")
println("  first use: ", run(() -> Main.R7W.W7 <: Arithmetic))

intlike(name, T, plusint) = """module $name
using TraitWorld
export $T
struct $T; v::Int; end
Base.:+(a::$T, b::$T) = $T(a.v + b.v)
Base.:-(a::$T, b::$T) = $T(a.v - b.v)
Base.:*(a::$T, b::$T) = $T(a.v * b.v)
Base.zero(::$T) = $T(0)
Base.one(::$T) = $T(1)
Base.oftype(::$T, n::Int) = $T(n)
Base.:(==)(a::$T, b::$T) = a.v == b.v
Base.isequal(a::$T, b::$T) = a.v == b.v
Base.isless(a::$T, b::$T) = a.v < b.v
Base.:<=(a::$T, b::$T) = a.v <= b.v
Base.Int(a::$T) = a.v
Base.hash(a::$T, h::UInt) = hash(a.v, h)
Base.:+(a::$T, n::Int) = $plusint
Base.:-(a::$T, n::Int) = a.v - n
Base.:*(a::$T, n::Int) = a.v * n
@implement Base.IntegerLike $T
end"""
println("== R8a: choice 8, a + n::Int returning the member itself (intended to pass)")
defmod(intlike("R8a", "I8a", "I8a(a.v + n)"))
println("  first use: ", run(() -> Main.R8a.I8a <: IntegerLike))
println("== R8b: choice 8, a + n::Int returning a type that is no member (must refuse)")
defmod(intlike("R8b", "I8b", "Float64(a.v + n)"))
println("  first use: ", run(() -> Main.R8b.I8b <: IntegerLike))

println("== R9: == at two variables bounded by IntegerLike, in a branch (no false refusal)")
defmod("""module R9P
using TraitWorld
@enforce_fully_typed @trait_module surface = TraitBase
export r9
function r9(a::T, b::U)::Bool where {T <: IntegerLike, U <: IntegerLike}
    return a == b ? true : false
end
end""")

println("== R10: 1 + a, the variable on the right (a false refusal?)")
defmod("""module R10P
using TraitWorld
@enforce_fully_typed @trait_module surface = TraitBase
export r10
function r10(a::T)::IntegerLike where {T <: IntegerLike}
    return a + 1
end
function r10b(a::T, b::T)::Bool where {T <: IntegerLike}
    return isless(a, b)
end
end""")

println("== R11: the boxes' same-type operations directly")
let A = Dynamic{Arithmetic}, I = Dynamic{IntegerLike}, O = Dynamic{Ordered}
    for (nm, f) in (("A(3) * A(3)", () -> A(3) * A(3)), ("I(1) + I(2)", () -> I(1) + I(2)), ("one(A(3))", () -> one(A(3))),
                    ("typeof(A(3) + 4)", () -> typeof(A(3) + 4)), ("isless(O(1), O(2.0))", () -> isless(O(1), O(2.0))),
                    ("I(Int8(1)) <= I(2)", () -> I(Int8(1)) <= I(2)))
        println("  ", nm, ": ", run(f))
    end
end
println("done")
