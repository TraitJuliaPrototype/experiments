# The Opus review of FT-T2, probe R4: a variable bounded by an intersection of sets with same-type operations.
using TraitWorld
const TW = TraitWorld
function defmod(src)
    try
        Core.eval(Main, Meta.parse(src)); println("  defines"); true
    catch e
        println("  refused: ", first(replace(sprint(showerror, e), "\n" => " | "), 900)); false
    end
end
println("== R14: T <: All{IntegerLike, Bounded}, typemax(a) - a (no false refusal?)")
defmod("""module Q14P
using TraitWorld
@enforce_fully_typed @trait_module surface = TraitBase
export room
function room(a::T)::T where {T <: All{IntegerLike, Bounded}}
    return typemax(a) - a
end
end""")
isdefined(Main, :Q14P) && println("  room(Int8(100)) = ", Base.invokelatest(Q14P.room, Int8(100)))
for m in methods(TW.check_signature); end
println("== R15: T <: All{Arithmetic, Ordered}, a + b in a branch on isless (no false refusal?)")
defmod("""module Q15P
using TraitWorld
@enforce_fully_typed @trait_module surface = TraitBase
export mx
function mx(a::T, b::T)::T where {T <: All{Arithmetic, Ordered}}
    return isless(a, b) ? b + b : a + a
end
end""")
println("done")
