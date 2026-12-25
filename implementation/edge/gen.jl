# gen.jl: random correct programs whose answers come through operations called at values known by their trait, as text (E-996). Used by rand.jl (a session) and genimg.jl (package images).
# A program has: the types and traits of `BASE`; general methods, one per operation and family, so that every member is right; memberships; callers (a form of place the value is known by its
# trait, an operation, one or two values); events (a method more or less specific, one replaced or deleted, a membership declared or taken back). Each method answers a number of its own, so an
# answer names the method it came from. What `drops/gen.jl` draws are lookups and asks the recorded edges; here a caller is asked for its answer.
using Random
const BASE = """
struct FX{P}; x::P; end
struct FY{P}; x::P; end
mutable struct FZ{P}; x::P; y::Int; end
struct S1 end
struct S2; x::Int; end
abstract type AB{T} end
struct FA{T} <: AB{T}; x::T; end
@trait Other
@trait Grow begin
    op1(x::Grow)::Int
    op2(x::Grow, y)::Int
    op3(y::Int, x::Grow)::Int
    op4(x::Grow)::Real
end
@trait Sub <: Grow
struct Hold; x::Grow; end
const SEEN = Ref(0); @noinline seen(x) = (SEEN[] += 1; nothing)
@noinline atset(x::Grow) = op1(x)
"""
const EXPORTS = "FX, FY, FZ, S1, S2, AB, FA, Other, Grow, Sub, Hold, seen, atset, op1, op2, op3, op4"
const FAMS = ["FX", "FY", "FZ", "S1", "S2", "FA"]
const VALS = Dict("FX" => ["FX(3)", "FX(3)", "FX(3.0)", "FX(\"a\")", "FX(S1())"], "FY" => ["FY(3)", "FY(:a)"], "FZ" => ["FZ(1,2)", "FZ(2.0,1)"], "S1" => ["S1()"], "S2" => ["S2(4)"], "FA" => ["FA(3)", "FA(2.0)"])
const NARROW = Dict("FX" => ["FX{Int}", "FX{Int}", "FX{<:Real}", "FX{Float64}", "FX{S1}", "Union{FX{Int},S1}", "Union{FX{Int},FY{Int}}"], "FY" => ["FY{Int}", "FY{Symbol}", "FY{<:Real}"], "FZ" => ["FZ{Int}", "FZ{<:Real}"], "S1" => ["S1"], "S2" => ["S2"], "FA" => ["FA{Int}", "FA{<:Real}", "AB{Int}"])
const SETS = ["Sub", "Sub", "All{Grow,Other}", "All{Sub,Other}", "Sub", "Grow", "Union{Sub,Nothing}"]
const MEMS = ["Sub FX{P} where {P}", "Sub FX{Int}", "Sub FY{P} where {P}", "Sub FY{P} where {P<:Real}", "Sub S1", "Sub S2", "Sub AB{T} where {T}", "Sub FZ{P} where {P}", "Other FX{P} where {P}", "Other FX{Int}", "Other S1", "Other FY{P} where {P}", "Other AB{Int}", "Other FZ{Int}", "Other Grow"]
fam(f) = f in ("S1", "S2") ? f : f == "FA" ? "AB{T} where {T}" : "$f{P} where {P}"
mutable struct Gen; rng::Xoshiro; k::Int; end
pick(g, v) = rand(g.rng, v); chance(g, p) = rand(g.rng) < p; next!(g) = (g.k += 1)
# a method's body that answers `k`: a constant; opaque; a call not inlined; a branch on the value; through another operation; through a function of the trait; a loop
function body(g, op)
    k = next!(g); op == "op4" && chance(g, 0.3) && (k = k + 0.5)
    b = pick(g, 1:9)
    b <= 3 ? "$k" : b == 4 ? "Base.inferencebarrier($k)::$(typeof(k))" : b == 5 ? "(seen(w); $k)" : b == 6 ? "(Base.inferencebarrier(true)::Bool ? $k : -$k)" : b == 7 && op != "op2" ? "op2(w, 1) * 1000 + $k" :
    b == 8 && op != "op1" && op != "op2" ? "atset(w) * 1000 + $k" : "(s = $k; for i in 1:2; s += i; end; s - 3)"
end
sig(op, t, y = "") = op == "op2" ? "op2(w::$t, y$y)" : op == "op3" ? "op3(y::Int, w::$t)" : "$op(w::$t)"
meth(g, op, t, y = "") = string(sig(op, t, y), " = ", body(g, op))
opof(m) = m[1:3]
function general(g)
    ms = String[]
    for op in ("op1", "op2", "op3", "op4"), f in FAMS; push!(ms, meth(g, op, f)); end
    ms
end
newmethod(g) = (op = pick(g, ["op1", "op1", "op1", "op2", "op3", "op4"]); t = chance(g, 0.75) ? pick(g, NARROW[pick(g, ["FX", "FX", "FX", FAMS...])]) : pick(g, SETS); meth(g, op, t, op == "op2" ? pick(g, ["", "::Int", "::Union{Int,Nothing}", "::Any"]) : ""))
head(m) = m[1:first(findfirst(" = ", m))-1]
# a caller: `define` gives its functions with a suffix, so that the same text makes a caller that shares no code of its own with the first
struct Caller; form::String; op::String; v::String; w::String; y::String; end
const FORMS = ["box", "set", "noset", "vec", "vec", "load", "load", "field", "any", "union", "ref", "sum", "map", "ret", "nosp", "try", "test", "plain", "two"]
value(g) = pick(g, VALS[pick(g, ["FX", "FX", "FX", FAMS...])])
caller(g) = Caller(pick(g, FORMS), pick(g, ["op1", "op1", "op1", "op2", "op3", "op4"]), value(g), value(g), pick(g, ["1", "1", "nothing", "Base.inferencebarrier(1)", "2.0"]))
function define(c::Caller, s)
    o(x) = c.op == "op2" ? "op2($x, $(c.y))" : c.op == "op3" ? "op3(1, $x)" : "$(c.op)($x)"
    n = "c$s()"; V = c.v; W = c.w; f = c.form
    f == "box" ? "$n = $(o("Dynamic{Grow}($V)"))" :
    f == "set" ? "h$s(x::Grow) = $(o("x")); $n = h$s($V)" :
    f == "noset" ? "@noinline h$s(x::Grow) = $(o("x")); $n = h$s($V)" :
    f == "vec" ? "$n = (v = Vector{Grow}(undef, 1); v[1] = $V; $(o("v[1]")))" :
    f == "load" ? "@noinline h$s(v) = $(o("v[1]")); $n = h$s(Grow[$V])" :
    f == "field" ? "@noinline h$s(h) = $(o("h.x")); $n = h$s(Hold($V))" :
    f == "any" ? "h$s(x::Grow) = $(o("x")); $n = h$s(only(Any[$V]))" :
    f == "union" ? "@noinline h$s(r) = (x = r[]; x === nothing ? 0 : $(o("x"))); $n = h$s(Ref{Union{Nothing,Grow}}($V))" :
    f == "ref" ? "@noinline h$s(r) = $(o("r[]")); $n = h$s(Ref{Grow}($V))" :
    f == "sum" ? "@noinline h$s(v) = (s = 0; for x in v; s = 100000 * s + $(o("x")); end; s); $n = h$s(Grow[$V, $W])" :
    f == "map" ? "$n = Any[a for a in map(x -> $(o("x")), Grow[$V, $W])]" :
    f == "ret" ? "@noinline h$s(n)::Grow = n == 1 ? $V : $W; $n = $(o("h$s(1)"))" :
    f == "nosp" ? "@noinline h$s(@nospecialize(x::Grow)) = $(o("x")); $n = h$s($V)" :
    f == "try" ? "@noinline h$s(v) = try; $(o("v[1]")); catch e; string(nameof(typeof(e))); end; $n = h$s(Grow[$V])" :
    f == "test" ? "@noinline h$s(v) = (x = v[1]; x isa FX ? ($(o("x")), 1) : ($(o("x")), 2)); $n = h$s(Grow[$V])" :
    f == "two" ? "@noinline h$s(v) = ($(o("v[1]")), op1(v[2]), $(o("v[2]"))); $n = h$s(Grow[$V, $W])" :
                 "$n = $(o(V))"
end
ask(M, f) = try Base.invokelatest(Base.invokelatest(getglobal, M, f)) catch e; Symbol(nameof(typeof(e))) end
