# Review probes for G-6 (open issue 273): does a check at a definition answer for the instances a program composes?
# Run in a session; each verdict is `fully_typed`'s, the closed build's own check (traits §14).
using TraitWorld
function rep(name, f, argtypes)
    try
        r = fully_typed(f, argtypes)
        println("== ", name, " | closed: ", isfullytyped(r), " | session: ", isfullytyped(r; session = true),
                " | refusals: ", length(r.refusals), " | result: ", r.result)
        for x in r.refusals; println("     REFUSAL ", first(replace(x, "\n" => " "), 260)); end
    catch e
        println("== ", name, " | ERROR ", first(sprint(showerror, e), 500))
    end
    flush(stdout)
end
probe(name, code) = try
    Base.include_string(Main, code, name)
catch e
    println("## ", name, " stopped: ", first(sprint(showerror, e), 700)); flush(stdout)
end

# P1: a method at a trait, read by the closed check at the box while the trait has no member, then with one
probe("P1", raw"""
module P1
using TraitWorld
@trait_module
export X1, val1, use1
@trait X1 begin
    val1(x::X1)::Float64
end
hole(v) = Base.inferencebarrier(v) + 1          # a call at Any: no build resolves it
use1(x::X1) = hole(val1(x))
end
println("P1 check_definitions: ", try check_definitions(P1) catch e; first(sprint(showerror, e), 300) end)
rep("P1 use1 at the box, no member", P1.use1, (Dynamic{P1.X1},))
module P1Prog
using TraitWorld
import ..P1
struct M1; v::Float64; end
P1.val1(m::M1) = m.v
@implement P1.X1 M1
end
rep("P1 use1 at the box, one member", P1.use1, (Dynamic{P1.X1},))
rep("P1 use1 at the member", P1.use1, (P1Prog.M1,))
""")

# P2: a method at a trait with a free parameter (an associated type): checked at a stand-in, met at other values
probe("P2", raw"""
module P2
using TraitWorld
@trait_module
export Col2, cget2, clen2, total2
@trait Col2{T} begin
    T = eltype(Self)
    clen2(c::Col2)::Int
    cget2(c::Col2{T}, i::Int)::T
end
clen2(v::Vector) = length(v)
cget2(v::Vector, i::Int) = v[i]
@implement Col2{T} Vector{T} where {T}
function total2(c::Col2{T}) where {T}
    s = cget2(c, 1)
    for i in 2:clen2(c)
        s = s + cget2(c, i)
    end
    return s
end
end
println("P2 check_definitions: ", try check_definitions(P2) catch e; first(sprint(showerror, e), 300) end)
println("P2 box_signature(total2): ", TraitWorld.box_signature(first(methods(P2.total2))))
rep("P2 total2 at Vector{Float64}", P2.total2, (Vector{Float64},))
rep("P2 total2 at Vector{Any}", P2.total2, (Vector{Any},))
rep("P2 total2 at Vector{Real}", P2.total2, (Vector{Real},))
rep("P2 total2 at the box of Col2{Float64}", P2.total2, (Dynamic{P2.Col2{Float64}},))
rep("P2 total2 at the box of Col2{Real}", P2.total2, (Dynamic{P2.Col2{Real}},))
""")

# P3: the owner of a member adds a method of the trait package's exported function at its own type
probe("P3", raw"""
module P3
using TraitWorld
@trait_module
export X3, val3, describe3, use3, use3b
@trait X3 begin
    val3(x::X3)::Float64
end
describe3(x::X3) = val3(x)
use3(x::X3) = describe3(x) + 1.0
use3b(x::X3) = sum(describe3(x))
end
println("P3 check_definitions: ", try check_definitions(P3) catch e; first(sprint(showerror, e), 300) end)
module P3Prog
using TraitWorld
import ..P3
struct M3; v::Float64; end
P3.val3(m::M3) = m.v
@implement P3.X3 M3
struct N3; v::Float64; end
P3.val3(n::N3) = n.v
@implement P3.X3 N3
P3.describe3(m::M3) = "m3"               # another concrete result
P3.describe3(n::N3) = Any[n.v]           # a concrete type with an abstract parameter
end
rep("P3 use3 at the box", P3.use3, (Dynamic{P3.X3},))
rep("P3 use3 at M3 (describe3 at M3 returns a String)", P3.use3, (P3Prog.M3,))
rep("P3 use3b at the box", P3.use3b, (Dynamic{P3.X3},))
rep("P3 use3b at N3 (describe3 at N3 returns a Vector{Any})", P3.use3b, (P3Prog.N3,))
rep("P3 use3b at the wrapper of N3", P3.use3b, (typeof(compiled_for(P3Prog.N3(1.0))),))
""")

# P5: two packages each add a method at their own trait to one exported function; a program's type joins both
probe("P5", raw"""
module P5A
using TraitWorld
@trait_module
export X5, v5, g5, use5
@trait X5 begin
    v5(x::X5)::Float64
end
g5(x::X5) = v5(x)
use5(x::X5) = g5(x) + 1.0
end
module P5B
using TraitWorld
import ..P5A
@trait_module
export Y5, w5
@trait Y5 begin
    w5(y::Y5)::Float64
end
P5A.g5(y::Y5) = w5(y) * 2
end
module P5Prog
using TraitWorld
import ..P5A, ..P5B
struct M5; v::Float64; end
P5A.v5(m::M5) = m.v
P5B.w5(m::M5) = m.v
@implement P5A.X5 M5
@implement P5B.Y5 M5
end
rep("P5 use5 at the box of X5", P5A.use5, (Dynamic{P5A.X5},))
rep("P5 use5 at M5 (a member of X5 and Y5)", P5A.use5, (P5Prog.M5,))
rep("P5 use5 at the wrapper of M5", P5A.use5, (typeof(compiled_for(P5Prog.M5(1.0))),))
""")

# P6: a family's member at a parameter the package never saw
probe("P6", raw"""
module P6
using TraitWorld
@trait_module
export Shp6, area6, total6, Fam6
@trait Shp6 begin
    area6(s::Shp6)::Float64
end
struct Fam6{T}; x::T; end
area6(f::Fam6) = Float64(f.x)
@implement Shp6 Fam6{T} where {T}
total6(v::Vector{Shp6}) = area6(v[1])
end
main6a(args::Vector{String}) = P6.total6(P6.Shp6[P6.Fam6(length(args))])
main6b(args::Vector{String}) = P6.total6(P6.Shp6[P6.Fam6{Any}(length(args))])
main6c(args::Vector{String}) = P6.total6(P6.Shp6[P6.Fam6{Real}(length(args))])
rep("P6 main with Fam6{Int}", main6a, (Vector{String},))
rep("P6 main with Fam6{Any}", main6b, (Vector{String},))
rep("P6 main with Fam6{Real}", main6c, (Vector{String},))
""")

# P4: a loop over a value known only as Iterable{Float64} (the contract declares the state Any)
probe("P4", raw"""
module P4
using TraitWorld
@trait_module
export tot4
tot4(xs::Iterable{Float64}) = (s = 0.0; for x in xs; s += x; end; s)
end
struct Countdown4; n::Int; end
Base.iterate(c::Countdown4) = c.n > 0 ? (Float64(c.n), (c.n - 1, :s)) : nothing
Base.iterate(c::Countdown4, st::Tuple{Int, Symbol}) = st[1] > 0 ? (Float64(st[1]), (st[1] - 1, :s)) : nothing
Base.eltype(::Type{Countdown4}) = Float64
@implement Iterable{Float64} Countdown4
main4a(args::Vector{String}) = P4.tot4([1.0, 2.0])
main4b(args::Vector{String}) = (v = Iterable{Float64}[[1.0, 2.0]]; P4.tot4(v[1]))
main4c(args::Vector{String}) = (v = Iterable{Float64}[[1.0, 2.0], Countdown4(3)]; P4.tot4(v[1]) + P4.tot4(v[2]))
main4d(args::Vector{String}) = P4.tot4(Dynamic{Iterable{Float64}}(Countdown4(length(args))))
rep("P4 loop at Vector{Float64}", main4a, (Vector{String},))
rep("P4 loop at an element of Vector{Iterable{Float64}}, one member", main4b, (Vector{String},))
rep("P4 loop at an element of Vector{Iterable{Float64}}, two members", main4c, (Vector{String},))
rep("P4 loop at a box of Iterable{Float64}", main4d, (Vector{String},))
""")

# P9: an exception caught and printed; a task's result
probe("P9", raw"""
f9(x::Int) = try
    x > 0 ? x : throw(ArgumentError("neg"))
catch e
    println(Core.stdout, e); 0
end
g9(x::Int) = fetch(Threads.@spawn x + 1) + 1
h9(x::Int) = sprint(showerror, ArgumentError("n = $x"))
rep("P9 catch e; println(Core.stdout, e)", f9, (Int,))
rep("P9 fetch(@spawn …) + 1", g9, (Int,))
rep("P9 sprint(showerror, ArgumentError(…))", h9, (Int,))
""")
println("done")
