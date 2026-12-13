# The Opus review of FT-T2, probe R2: R1's stack overflow located; an isa branch that cannot convert; two existentials
# of a same-type trait; the box bound at T in a fully typed package's own code.
using TraitWorld
const TW = TraitWorld
function defmod(src)
    try
        Core.eval(Main, Meta.parse(src)); println("  defines"); true
    catch e
        println("  refused: ", first(replace(sprint(showerror, e), "\n" => " | "), 1200)); false
    end
end
run(f) = try repr(Base.invokelatest(f)) catch e; string("raises ", typeof(e), ": ", first(sprint(showerror, e), 160)) end

println("== R1 again: where fully_typed overflows at poly(::Dynamic{Arithmetic})")
defmod("""module Q1P
using TraitWorld
@enforce_fully_typed @trait_module surface = TraitBase
export poly
function poly(x::T)::T where {T <: Arithmetic}
    return x * x + one(x)
end
export sq
function sq(x::T)::T where {T <: Arithmetic}
    return x * x
end
end""")
for (nm, f) in (("poly", :poly), ("sq", :sq))
    try
        r = Base.invokelatest(fully_typed, getglobal(Q1P, f), (Dynamic{Arithmetic},))
        println("  ", nm, ": isfullytyped = ", isfullytyped(r))
    catch e
        bt = catch_backtrace()
        fr = String[]
        for s in Base.stacktrace(bt)
            n = string(s.func, " ", basename(string(s.file)), ":", s.line)
            (isempty(fr) || fr[end] != n) && push!(fr, n)
            length(fr) >= 40 && break
        end
        println("  ", nm, ": raises ", typeof(e), "; frames:\n    ", join(fr, "\n    "))
    end
end

println("== R6b: an isa branch at T <: IntegerLike returning a String (must refuse)")
defmod("""module Q6P
using TraitWorld
@enforce_fully_typed @trait_module surface = TraitBase
export r6
function r6(a::T)::T where {T <: IntegerLike}
    a isa Int && return "s"
    return a
end
end""")

println("== R12: two existentials of a same-type trait, x + y (the contract: same type only)")
defmod("""module Q12I
using TraitWorld
export J
struct J; v::Int; end
Base.:+(a::J, b::J) = J(a.v + b.v)
Base.:-(a::J, b::J) = J(a.v - b.v)
Base.:*(a::J, b::J) = J(a.v * b.v)
Base.zero(::J) = J(0)
Base.one(::J) = J(1)
Base.oftype(::J, n::Int) = J(n)
Base.:(==)(a::J, b::J) = a.v == b.v
Base.isequal(a::J, b::J) = a.v == b.v
Base.isless(a::J, b::J) = a.v < b.v
Base.:<=(a::J, b::J) = a.v <= b.v
Base.Int(a::J) = a.v
Base.hash(a::J, h::UInt) = hash(a.v, h)
Base.:+(a::J, n::Int) = J(a.v + n)
Base.:-(a::J, n::Int) = J(a.v - n)
Base.:*(a::J, n::Int) = J(a.v * n)
@implement Base.IntegerLike J
end""")
if defmod("""module Q12P
using TraitWorld
@enforce_fully_typed @trait_module surface = TraitBase
export ex2
function ex2(x::IntegerLike, y::IntegerLike)::IntegerLike
    return x + y
end
end""")
    defmod("""module Q12Prog
using ..Q12P, ..Q12I
main(args::Vector{String}) = Int(ex2(J(1), Int8(length(args))))
end""")
    try
        r = Base.invokelatest(fully_typed, Base.invokelatest(getglobal, Q12Prog, :main), (Vector{String},))
        println("  program: isfullytyped = ", isfullytyped(r))
    catch e
        println("  program: check raises ", typeof(e))
    end
    println("  run: ", run(() -> Q12Prog.main(String[])))
end

println("== R13: a fully typed package binds T at the box in its own code (package check)")
defmod("""module Q13P
using TraitWorld
@enforce_fully_typed @trait_module surface = TraitBase
export addi, twice
function addi(a::T, b::T)::T where {T <: IntegerLike}
    return a + b
end
function twice(h::Dynamic{IntegerLike})::IntegerLike
    return addi(h, h)
end
end""")
isdefined(Main, :Q13P) && println("  run: ", run(() -> Q13P.twice(Dynamic{IntegerLike}(Int8(2)))))
println("done")
