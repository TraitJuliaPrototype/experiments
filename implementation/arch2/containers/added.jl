# The probe "whose property fully typed is": a second fully typed module adds a member, then modules that are not fully typed add members that
# break the contract. Each a top-level module (two modules inside one enclosing module count as one package). Verdicts of the port before
# and after each step, and all the library says by itself.     julia added.jl
using TraitWorld
quiet(f) = Base.with_logger(f, Base.CoreLogging.NullLogger())
quiet(() -> (include("../tier.jl"); include("trait.jl")))
one(s, n = 700) = first(replace(string(s), r"\s+" => " "), n)
verdicts() = Dict((string(M), v.method.line, v.method.name, string(v.sig)) => (v.verdict, length(v.faults)) for M in (TraitCounters, TraitHeaps) for v in Base.invokelatest(check_bounds, M).verdicts)
const V0 = verdicts()
report(when) = (v = verdicts(); println("VERDICTS\t$when\tpass $(count(x -> x[1] === :pass, values(v))) of $(length(v))\tchanged: ", [k => (get(V0, k, nothing), v[k]) for k in keys(v) if get(V0, k, nothing) != v[k]]))
report("the port alone")
function step(name, code)
    io = IOBuffer(); p = Pipe()
    r = redirect_stdio(; stderr = p) do
        try Base.with_logger(() -> include_string(Main, code, name), Base.CoreLogging.SimpleLogger(io)); "defined"
        catch e; while e isa LoadError; e = e.error; end; "REFUSED " * sprint(showerror, e); end
    end
    close(p.in); println("STEP\t$name\t", one(r)); s = one(String(take!(io)) * " " * read(p, String), 1500); println("SAYS\t", isempty(strip(s)) ? "(nothing)" : s)
    report("after $name")
end
run(what, f) = println("RUN\t$what\t", try one(Base.invokelatest(f), 200) catch e; "RAISES " * one(sprint(showerror, e), 260) end)
number(T; add = "$T(a.x + b.x)", less = "a.x < b.x", rest = "") = """
    struct $T; x::Int; end
    Base.:+(a::$T, b::$T) = $add
    Base.:-(a::$T, b::$T) = $T(a.x - b.x); Base.:-(a::$T) = $T(-a.x); Base.:*(a::$T, b::$T) = $T(a.x * b.x)
    Base.zero(::Type{$T}) = $T(0); Base.zero(::$T) = $T(0); Base.one(::Type{$T}) = $T(1); Base.one(::$T) = $T(1)
    $(less == "" ? "" : "Base.isless(a::$T, b::$T) = $less; Base.:<(a::$T, b::$T) = $less; Base.:(==)(a::$T, b::$T) = a.x == b.x")
    $rest
"""
use(T) = () -> (c = TraitCounters.Accumulator{Symbol,T}(); TraitCounters.inc!(c, :a, T(2)); TraitCounters.inc!(c, :b); TraitCounters.nlargest(c, 2))
step("1: a fully typed module adds a member", "module SecondPkg\nusing TraitWorld\n@enforce_fully_typed @trait_module\nexport Money\n" * number("Money") * "@implement Main.TraitCounters.Count Money\nend")
run("the port at SecondPkg.Money", () -> use(Main.SecondPkg.Money)())
step("2: not fully typed: a member without an order", "module ThirdA\nusing TraitWorld\n" * number("A"; less = "") * "@implement Main.TraitCounters.Count A\nend")
run("the port at ThirdA.A", () -> use(Main.ThirdA.A)())
step("3: not fully typed: a member whose + returns another type", "module ThirdB\nusing TraitWorld\n" * number("B"; add = "Float64(a.x + b.x)") * "@implement Main.TraitCounters.Count B\nend")
run("the port at ThirdB.B", () -> use(Main.ThirdB.B)())
step("4: not fully typed: a right member", "module ThirdC\nusing TraitWorld\n" * number("C") * "@implement Main.TraitCounters.Count C\nend")
run("the port at ThirdC.C", () -> use(Main.ThirdC.C)())
step("5: another module redefines its + with another result", "module FourthD\nimport ..ThirdC: C\nBase.:+(a::C, b::C) = \"no number\"\nend")
run("the port at ThirdC.C", () -> use(Main.ThirdC.C)())
step("6: a member whose + raises", "module ThirdE\nusing TraitWorld\n" * number("E"; add = "nosuchfunction(a, b)") * "@implement Main.TraitCounters.Count E\nend")
run("the port at ThirdE.E", () -> use(Main.ThirdE.E)())
step("7: not fully typed: a method of get at its own key that breaks the declaration", "module ThirdF\nstruct K; x::Int; end\nBase.get(d::Dict{K,V}, k::K, default) where {V} = :nothing\nend")
run("ct[k] at ThirdF.K", () -> TraitCounters.Accumulator{Main.ThirdF.K,Int}()[Main.ThirdF.K(1)])
step("8: not fully typed: a key without a right hash", "module ThirdG\nstruct K; x::Int; end\nBase.hash(::K, h::UInt) = \"h\"\nend")
run("counter at ThirdG.K", () -> TraitCounters.counter([Main.ThirdG.K(1)]))
step("9: not fully typed: a method of the port's own function at its own member, another result", "module ThirdH\nimport ..TraitCounters\nimport ..ThirdC: C\nTraitCounters.inc!(ct::TraitCounters.Accumulator{K,C}, x::K) where {K} = \"text\"\nend")
run("the port at ThirdC.C", () -> use(Main.ThirdC.C)())
step("10: not fully typed: a member whose order raises at some values", "module ThirdI\nusing TraitWorld\n" * number("H"; less = "a.x < b.x || (a.x == b.x ? false : error(\"no order\"))") * "@implement Main.TraitCounters.Count H\nend")
run("the port at ThirdI.H", () -> use(Main.ThirdI.H)())
