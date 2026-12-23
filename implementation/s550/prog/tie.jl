# E-947 (a): who may break a tie, in one session. Each package is a module at top level (modules inside one enclosing module
# count as one package). Core9 has the trait and the function, Diag9 and Sparse9 a type and a method each; every row defines
# one method in a module of its own (fully typed: a pirate is refused; plain: followed, with a warning where code ends).
#     julia tie.jl
using TraitWorld, Logging
struct Take <: AbstractLogger; out::Vector{String}; end
Logging.min_enabled_level(::Take) = Logging.Warn; Logging.shouldlog(::Take, a...) = true
Logging.handle_message(l::Take, level, msg, a...; k...) = (push!(l.out, string(msg)); nothing)
const T = Take(String[]); global_logger(T); const BAD = Ref(0)
const S = TraitWorld.STRICT[]
module Core9
using TraitWorld
@enforce_fully_typed @trait_module
export Mat, entry, mul, gram, mul2, mul3, mul4, mul5, mul6, XT, YT
@trait Mat begin
    entry(m::Mat)::Float64
end
@trait XT; @trait YT
@declare mul(a, b)::Float64
mul(a::Mat, b::Mat) = entry(a) * entry(b)
gram(a::Mat, b::Mat)::Float64 = mul(a, b) + 1.0
end
module Core9b
using TraitWorld
export mul2, mul3, mul4, mul5, mul6, hidden
function mul2 end; function mul3 end; function mul4 end; function mul5 end; function mul6 end; function hidden end
end
module Diag9
using TraitWorld, ..Core9, ..Core9b
import ..Core9, ..Core9b
@enforce_fully_typed @trait_module
export DiagA, DiagB
struct DiagA; d::Float64; end
struct DiagB; d::Float64; end
@implement Mat DiagA begin entry(m) = m.d end
@implement Mat DiagB begin entry(m) = m.d end
Core9.mul(a::DiagA, b::Mat) = a.d * entry(b)
Core9b.mul2(a::DiagA, b::Mat) = 1
Core9b.mul4(a::DiagA, b::Mat; k = 1) = 1
end
module Sparse9
using TraitWorld, ..Core9, ..Core9b
import ..Core9, ..Core9b
@enforce_fully_typed @trait_module
export SparseB, SparseC
struct SparseB; nz::Float64; end
struct SparseC; nz::Float64; end
@implement Mat SparseB begin entry(m) = m.nz end
@implement Mat SparseC begin entry(m) = m.nz end
Core9.mul(a::Mat, b::SparseB) = b.nz * entry(a)
Core9b.mul2(a::Mat, b::Union{SparseB,SparseC}) = 2
Core9b.mul4(a::Mat, b::SparseB; k = 1) = 2
end
module TraitX9; using TraitWorld, ..Core9b; import ..Core9b; export X9; @trait X9; Core9b.mul3(::X9) = :x; Core9b.mul5(::X9, ::Int) = :x; end
module TraitY9; using TraitWorld, ..Core9b; import ..Core9b; export Y9; @trait Y9; Core9b.mul3(::Y9) = :y; Core9b.mul5(::Y9, ::Int) = :y; end
module Types9; using TraitWorld, ..TraitX9, ..TraitY9; export S9, R9; struct S9 end; struct R9 end; end
module Own9; using TraitWorld, ..Core9b, ..Diag9, ..Sparse9; import ..Core9b; end
using .Core9, .Core9b, .Diag9, .Sparse9, .TraitX9, .TraitY9, .Types9
# a third owner's narrower method inside the tie: the owner of Diag9's type decides (DiagA, SparseC) of mul2
Core.eval(Diag9, :(using ..Sparse9)); Core.eval(Diag9, :(Core9b.mul2(a::DiagA, b::SparseC) = 12))
println("the reports so far:"); foreach(s -> println("  ", replace(s, "\n" => "\n  ")), T.out)

tr(f) = try string(Base.invokelatest(f)) catch e; e isa MethodError ? (occursin("ambiguous", sprint(showerror, e)) ? "ambiguous" : "no method") : string(typeof(e)) end
const N = Ref(0)
# define `ex` in a new module at top level, `typed` or plain; want: :defined or :refused, and whether a pirate is reported
function row(what, typed, ex, want::Symbol, pirate::Bool, calls...)
    N[] += 1; empty!(T.out); nm = Symbol(:Glue, N[])
    before = [tr(c) for c in calls]
    head = typed ? :(@enforce_fully_typed @trait_module) : nothing
    e = try
        Core.eval(Main, Expr(:toplevel, Expr(:module, true, nm, Expr(:block, LineNumberNode(1, Symbol("Glue.jl")),
            :(using TraitWorld, ..Core9, ..Core9b, ..Diag9, ..Sparse9, ..TraitX9, ..TraitY9, ..Types9), :(import ..Core9, ..Core9b), head, ex)))); nothing
    catch e; e isa LoadError ? e.error : e end
    got = e === nothing ? :defined : :refused
    said = any(s -> occursin("pirate ended", s), T.out)
    ok = got === want && said === pirate; BAD[] += !ok
    println(rpad(what, 66), typed ? " typed " : " plain ", rpad(got, 8), said ? " reported " : "          ", ok ? "as expected" : "NOT AS EXPECTED", "  ", join(string.(before, " -> ", [tr(c) for c in calls]), ", "))
    e === nothing || println("      ", first(replace(sprint(showerror, e), "\n" => " "), 330))
    foreach(s -> println("      ", first(replace(s, "\n" => " "), 420)), T.out)
end
a, b, c = DiagA(2.0), SparseB(3.0), SparseC(5.0)
g(x, y) = gram(x, y); tr(() -> g(a, b)); g(a, c); g(DiagB(1.0), b)          # compiled by facts, the tie and what works beside it
println("\n== the tie of two packages at (DiagA, SparseB)")
row("wider than the tie: (Union{DiagA,DiagB}, SparseB)", true, :(Core9.mul(a::Union{DiagA,DiagB}, b::SparseB) = 0.0), :refused, false, () -> g(a, b), () -> g(DiagB(1.0), b))
row("a call that works: (DiagA, SparseC)", true, :(Core9.mul(a::DiagA, b::SparseC) = 0.0), :refused, false, () -> g(a, c))
row("the tie itself", true, :(Core9.mul(a::DiagA, b::SparseB) = a.d * b.nz), :defined, false, () -> g(a, b))
row("another package, the same tie again", true, :(Core9.mul(a::DiagA, b::SparseB) = 0.0), :refused, false, () -> g(a, b))
row("another package, plain", false, :(Core9.mul(a::DiagA, b::SparseB) = -1.0), S ? :refused : :defined, !S, () -> g(a, b))
println("\n== a tie with a narrower method inside it")
h2(x, y) = mul2(x, y); tr(() -> h2(a, b)); h2(a, c)
row("(DiagA, Union{SparseB,SparseC}): the narrower keeps its call", true, :(Core9b.mul2(a::DiagA, b::Union{SparseB,SparseC}) = 3), :defined, false, () -> h2(a, b), () -> h2(a, c))
println("\n== keywords: a method the tied ones do not have")
row("(DiagA, SparseB; k), as the tied have", true, :(Core9b.mul4(a::DiagA, b::SparseB; k = 1) = 3), :defined, false, () -> mul4(a, b), () -> mul4(a, b; k = 2))
row("(DiagA, SparseB, more)", true, :(Core9b.mul2(a::DiagA, b::SparseB, z...) = 3), :refused, false, () -> mul2(a, b, 1))
println("\n== a tie of two traits, before and after a type is a member of both")
row("(All{X9,Y9}), no member yet", true, :(Core9b.mul3(::Core.All{X9,Y9}) = :both), :defined, false)
Core.eval(Types9, :(@implement X9 S9))
try Core.eval(Types9, :(@implement Y9 S9)) catch e; println("  (strict mode refuses the membership that ties, until the method is there: ", first(sprint(showerror, e isa LoadError ? e.error : e), 60), ")") end
row("(All{X9,Y9}, Int), a member that ties", true, :(Core9b.mul5(::Core.All{X9,Y9}, ::Int) = :both), :defined, false, () -> mul3(S9()), () -> mul5(S9(), 1))
S && (Core.eval(Types9, :(@implement Y9 S9)); println("  with the method: S9 in Y9, mul5(S9(), 1) = ", tr(() -> mul5(S9(), 1))))
row("(All{X9,Y9}, Any)", true, :(Core9b.mul5(::Core.All{X9,Y9}, ::Any) = :both), :refused, false)
println("\n== an owner-only function: judged by its owner alone")
Core.eval(Core9b, :(@owner_only mul6; mul6(::Int, ::Any) = 1; mul6(::Any, ::Int) = 2))
row("(Int, Int) of an owner-only function", true, :(Core9b.mul6(::Int, ::Int) = 3), :refused, false, () -> mul6(1, 1))
println("\n== the same package writes its method again")
empty!(T.out); r = try Core.eval(Glue3, :(Core9.mul(a::DiagA, b::SparseB) = 7.0)); "defined" catch e; first(sprint(showerror, e), 200) end
println(r, "  ", T.out, " (another package's method is there now: refused as a pirate)")
r = try Core.eval(Glue6, :(Core9b.mul2(a::DiagA, b::Union{SparseB,SparseC}) = 4)); "defined" catch e; first(sprint(showerror, e), 200) end
println(r, "  ", T.out, "  ", tr(() -> h2(a, b)))
println("rows not as expected: ", BAD[])
