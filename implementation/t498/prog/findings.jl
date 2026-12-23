# The finding of the stage outside its rule, with its control (README, "Findings"):   jl.sh <base|fix> prog/findings.jl
using TraitWorld
module P
using TraitWorld
export Sh, Add, A, area, plus, two, run1
@trait Sh begin; area(s::Self)::Float64; end
@trait Add begin; plus(a::Self, b::Self)::Self; end
struct A; end
area(::A) = 1.0; plus(a::A, ::A) = a
@implement Sh A; @implement Add A
function two end
end
using .P
const K = Ref(0)
function define(opt, src)
    nm = Symbol("M", K[] += 1)
    r = try Core.eval(Main, Meta.parse("module $nm\nusing TraitWorld, Main.P\n$opt\n$src\nend")); "defined" catch e; e isa LoadError && (e = e.error); string("refused: ", nameof(typeof(e))) end
    return (r, Base.invokelatest(getglobal, Main, nm))
end
say(n, xs...) = println(rpad(n, 5), xs...)
# 505: rule 17 and a trait at a vararg
for (n, a, b) in [("one argument", "x::Sh", "x::Add"), ("a vararg", "x::Sh...", "x::Add...")]
    k = Symbol(n)
    M1 = define("", "P.two(::Val{:$(K[])}, $a) = 1")[2]; v = K[] - 1
    M2 = define("", "P.two(::Val{:$v}, $b) = 2")[2]
    m = only(filter(m -> m.module === M2, collect(methods(P.two))))
    r = try P.two(Val(v), A()); "a result" catch e; string(nameof(typeof(e)), occursin("ambiguous", sprint(showerror, e)) ? " (ambiguous)" : "") end
    say("505", rpad(n, 14), ": rule 17 lists ", length(TraitWorld.method_ambiguities(m)), "; the call gives ", r)
end
