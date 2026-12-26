# Point 4: may a type variable be bound to a box? The reading to test: yes, unless the bound's trait speaks of `Self` in more than
# the receiver. Per case: a generic method (its check's verdict), a checked caller that binds the variable to a box, and the run at
# boxes of different objects. A counterexample is a method and a caller that pass, a bound that speaks of `Self` in the receiver
# alone, and a run that raises or gives what no one type would.
include("../../types/probes/common.jl")
global_(n) = Base.invokelatest(getglobal, Main, n)
"the verdicts and faults; the residuals (what the check rests on) are left out"
function faults(M)
    for v in Base.invokelatest(TW.Bounds.check_bounds, M).verdicts
        println("   ", rpad(string(v.method.name), 10), " ", v.verdict, "  rt=", v.rt)
        for f in v.faults; println("        fault ", f.kind, ": ", first(string(f.what), 330)); end
    end
end
module Ob
using TraitWorld
export Splits, pieces, Speaks, speak, Named, named, Again, again, Merges, merge2, Tagged, key, Greets, nam, greet, Loud, loud, plus, Cat, Dog, Meters, Seconds
@trait Speaks begin speak(x::Speaks)::String end                      # Self in the receiver alone
@trait Named begin named(::Type{Self})::String end                    # an operation at the type
@trait Again begin again(x::Again)::Self end                          # a result Self
@trait Merges begin merge2(x::Merges, y::Self)::String end            # a second argument Self, a result of another type
@trait Tagged{K} begin K = eltype(Self); key(x::Tagged{K})::K end       # an associated type
@trait Greets begin nam(x::Greets)::String; greet(x::Greets)::String = string("a ", nam(x)) end   # a default
@trait Loud <: Speaks begin plus(x::Loud, y::Self)::String end        # a subtrait that speaks of Self twice
@trait Splits begin pieces(x::Splits)::Vector{Self} end               # a result that holds Self
struct Cat; n::Int; end
struct Dog; s::String; end
speak(c::Cat) = "cat"; speak(d::Dog) = "dog"
named(::Type{Cat}) = "Cat"; named(::Type{Dog}) = "Dog"
again(c::Cat) = Cat(c.n + 1); again(d::Dog) = Dog(d.s * "!")
merge2(a::Cat, b::Cat) = "cats"; merge2(a::Dog, b::Dog) = "dogs"
Base.eltype(::Type{Cat}) = Int; Base.eltype(::Type{Dog}) = String
key(c::Cat) = c.n; key(d::Dog) = d.s
pieces(x::Cat) = [x, x]; pieces(x::Dog) = [x, x]
nam(c::Cat) = "cat"; nam(d::Dog) = "dog"; greet(d::Dog) = "THE dog"
plus(a::Cat, b::Cat) = "2 cats"; plus(a::Dog, b::Dog) = "2 dogs"
@implement Splits Cat; @implement Splits Dog
@implement Loud Cat; @implement Named Cat; @implement Again Cat; @implement Merges Cat; @implement Greets Cat
@implement Loud Dog; @implement Named Dog; @implement Again Dog; @implement Merges Dog; @implement Greets Dog
@implement Tagged{Int} Cat; @implement Tagged{String} Dog
struct Meters; v::Float64; end
struct Seconds; v::Float64; end
for T in (:Meters, :Seconds)
    @eval begin
        Base.:+(a::$T, b::$T) = $T(a.v + b.v); Base.:-(a::$T, b::$T) = $T(a.v - b.v); Base.:-(a::$T) = $T(-a.v)
        Base.zero(::$T) = $T(0.0); Base.zero(::Type{$T}) = $T(0.0)
    end
end
@implement Additive Meters; @implement Additive Seconds
end
using .Ob
n = 0
# `case(label, method text, name, box type, result type at the box, two objects)`
function case(label, src, f, BT, RT, objs)
    global n += 1; G, C = Symbol(:G, n), Symbol(:C, n)
    println("\n=== ", label, "\n    ", replace(strip(src), "\n" => "\n    "), "\n    called at Vector{", BT, "}")
    mod("the generic method", Meta.parse("module $G\nusing TraitWorld, ..Ob\n@enforce_fully_typed @trait_module\nexport $f\n$src\nend"))
    isdefined(Main, G) || return
    Base.invokelatest(faults, global_(G))
    mod("a checked caller at the box", Meta.parse("module $C\nusing TraitWorld, ..Ob, ..$G\n@enforce_fully_typed @trait_module\nexport call\ncall(v::Vector{$BT})::$RT = $f(v)\nend"))
    isdefined(Main, C) && Base.invokelatest(faults, global_(C))
    B = Base.invokelatest(Core.eval, Main, Meta.parse(BT)); g = Base.invokelatest(getglobal, global_(G), Symbol(f))
    for (a, b) in ((objs[1], objs[1]), objs)
        tr(() -> g(B[B(a), B(b)]), "run at boxes of $(typeof(a)), $(typeof(b))")
        isdefined(Main, C) && tr(() -> global_(C).call(B[B(a), B(b)]), "   the same through the checked caller")
    end
end
cd2 = (Cat(1), Dog("x")); ms = (Meters(1.0), Seconds(2.0))
sel = ARGS
want(k) = isempty(sel) || k in sel
want("sound") && for (l, s, f, r) in (
    ("keep, Self in the receiver alone", "function keep(v::Vector{T})::Vector{T} where {T <: Speaks}; w = [v[1]]; for i in 2:length(v); push!(w, v[i]); end; w; end", "keep", "Vector{Dynamic{Speaks}}"),
    ("viapick, Self in the receiver alone", "function pick(a::T, b::T)::T where {T <: Speaks}; speak(a) == speak(b) ? a : b; end\nfunction viapick(v::Vector{T})::T where {T <: Speaks}; pick(v[1], v[2]); end", "viapick", "Dynamic{Speaks}"),
    ("typeof(v[1]) === T", "function same(v::Vector{T})::Bool where {T <: Speaks}; typeof(v[1]) === T; end", "same", "Bool"),
    ("the operation, twice", "function two(v::Vector{T})::String where {T <: Speaks}; string(speak(v[1]), speak(v[2])); end", "two", "String"),
    ("keep, an unbounded variable", "function keep0(v::Vector{T})::Vector{T} where {T}; w = [v[1]]; for i in 2:length(v); push!(w, v[i]); end; w; end", "keep0", "Vector{Dynamic{Speaks}}"),
    )
    case(l, s, f, "Dynamic{Speaks}", r, cd2)
end
want("equal") && case("Equatable: Self twice, and forwarded by the box", "function eqs(v::Vector{T})::Bool where {T <: Base.Equatable}; v[1] == v[2]; end", "eqs", "Dynamic{Base.Equatable}", "Bool", (1, "a"))
want("less") && case("Comparable: Self twice, isless forwarded", "function les(v::Vector{T})::Bool where {T <: Base.Comparable}; isless(v[1], v[2]); end", "les", "Dynamic{Base.Comparable}", "Bool", (1, "a"))
want("second") && case("a second argument Self", "function mg(v::Vector{T})::String where {T <: Merges}; merge2(v[1], v[2]); end", "mg", "Dynamic{Merges}", "String", cd2)
want("result") && case("a result Self alone", "function ag(v::Vector{T})::Vector{T} where {T <: Again}; [again(v[1]), again(v[2])]; end", "ag", "Dynamic{Again}", "Vector{Dynamic{Again}}", cd2)
want("type") && case("an operation at the type", "function nt(v::Vector{T})::String where {T <: Named}; named(T); end", "nt", "Dynamic{Named}", "String", cd2)
want("assoc") && case("an associated type left open: two keys are of one type", "function same1(a::K, b::K)::Bool where {K}; typeof(a) === typeof(b); end\nfunction keys2(v::Vector{T})::Bool where {T <: Tagged}; same1(key(v[1]), key(v[2])); end", "keys2", "Dynamic{Tagged}", "Bool", cd2)
want("assoc2") && case("an associated type left open: a vector of the first key", "function keyv(v::Vector{T})::Int where {T <: Tagged}; w = [key(v[1])]; push!(w, key(v[2])); length(w); end", "keyv", "Dynamic{Tagged}", "Int", cd2)
want("assoc3") && case("an associated type stated", "function keyw(v::Vector{T})::Vector{K} where {K, T <: Tagged{K}}; [key(v[1]), key(v[2])]; end", "keyw", "Dynamic{Tagged{Int}}", "Vector{Int}", (Cat(1), Cat(2)))
want("default") && case("a default the member overrides", "function gr(v::Vector{T})::String where {T <: Greets}; string(greet(v[1]), greet(v[2])); end", "gr", "Dynamic{Greets}", "String", cd2)
want("narrow") && case("no bound, a test narrows to a trait that speaks of Self twice", "function nar(v::Vector{T})::Int where {T}; a = v[1]; b = v[2]; if a isa Additive; a + b; return 1; end; 0; end", "nar", "Dynamic{Additive}", "Int", ms)
want("narrow2") && case("a bound with Self in the receiver alone, a test narrows to its subtrait", "function nar2(v::Vector{T})::String where {T <: Speaks}; a = v[1]; b = v[2]; a isa Loud ? plus(a, b) : speak(a); end", "nar2", "Dynamic{Loud}", "String", cd2)
want("narrow3") && case("the test on the variable", "function nar3(v::Vector{T})::Int where {T}; if T <: Additive; v[1] + v[2]; return 1; end; 0; end", "nar3", "Dynamic{Additive}", "Int", ms)
want("narrow4") && case("the same, at a box whose own trait has Self in the receiver alone", "function nar4(v::Vector{T})::String where {T}; a = v[1]; b = v[2]; a isa Loud ? plus(a, b) : \"no\"; end", "nar4", "Dynamic{Speaks}", "String", cd2)
want("result2") && case("a result Self, beside a value of the variable", "function pk(a::T, b::T)::T where {T <: Again}; b; end\nfunction ag2(v::Vector{T})::T where {T <: Again}; pk(v[1], again(v[1])); end", "ag2", "Dynamic{Again}", "Dynamic{Again}", cd2)
want("nested") && case("a result that holds Self", "function ps(v::Vector{T})::Vector{T} where {T <: Splits}; pieces(v[1]); end", "ps", "Dynamic{Splits}", "Vector{Dynamic{Splits}}", cd2)
want("nested2") && case("a result that holds Self, beside a value of the variable", "function pk2(a::T, b::T)::T where {T <: Splits}; b; end\nfunction ps2(v::Vector{T})::T where {T <: Splits}; pk2(v[1], pieces(v[1])[1]); end", "ps2", "Dynamic{Splits}", "Dynamic{Splits}", cd2)
want("narrow5") && case("no bound, one value tested and used twice", "function nar5(v::Vector{T})::Int where {T}; a = v[1]; if a isa Additive; a + a; return 1; end; 0; end", "nar5", "Dynamic{Additive}", "Int", ms)
want("narrow6") && case("no bound, both values tested", "function nar6(v::Vector{T})::Int where {T}; a = v[1]; b = v[2]; if a isa Additive && b isa Additive; a + b; return 1; end; 0; end", "nar6", "Dynamic{Additive}", "Int", ms)
want("narrow7") && case("no bound, a barrier behind the test", "function dbl(x::S)::S where {S <: Additive}; x + x; end\nfunction nar7(v::Vector{T})::Int where {T}; a = v[1]; if a isa Additive; dbl(a); return 1; end; 0; end", "nar7", "Dynamic{Additive}", "Int", ms)
want("narrow8") && case("a bound with Self in the receiver alone, one value tested against its subtrait", "function nar8(v::Vector{T})::String where {T <: Speaks}; a = v[1]; a isa Loud ? plus(a, a) : speak(a); end", "nar8", "Dynamic{Loud}", "String", cd2)
want("keepadd") && case("no bound and no test, at a box whose trait speaks of Self twice", "function keepa(v::Vector{T})::Vector{T} where {T}; w = [v[1]]; push!(w, v[2]); w; end", "keepa", "Dynamic{Additive}", "Vector{Dynamic{Additive}}", ms)
want("set") && case("no bound, a set: a box whose trait does not name equality", "function nset(v::Vector{T})::Int where {T}; d = Dict(v[1] => 1); d[v[2]] = 2; length(d); end", "nset", "Dynamic{Speaks}", "Int", (Dog("x"), Cat(1)))
println("\n=== what Julia infers at the box, beside what a run gives")
for (t, op) in ((Again, again), (Merges, merge2))
    println("   ", op, " at Dynamic{", t, "}: ", op === again ? Base.infer_return_type(op, (Dynamic{t},)) : Base.infer_return_type(op, (Dynamic{t}, Dynamic{t})))
end
two_(b::Dynamic{Again}) = (r = again(b); (r, "reached"))
tr(() -> two_(Dynamic{Again}(Cat(1))), "code after again(box)")
println("   Base.infer_return_type of it: ", Base.infer_return_type(two_, (Dynamic{Again},)))
if isdefined(Main, :C9)
    println("   the checked caller C9.call at Vector{Dynamic{Again}}, which returns: ", Base.infer_return_type(global_(:C9).call, (Vector{Dynamic{Again}},)))
    after2 = Base.invokelatest(Core.eval, Main, :(v -> (r = C9.call(v); println("      reached, ", length(r)); length(r) + 1)))
    tr(() -> after2(Dynamic{Again}[Dynamic{Again}(Cat(1)), Dynamic{Again}(Cat(2))]), "code after it, compiled")
end
println("\n=== which traits have a same-type operation, or one at the type (`_same_type_trait`)")
for X in (Speaks, Named, Again, Merges, Splits, Loud, Greets, Additive, Floatable, Base.Equatable, Base.Comparable, Callable{Tuple{Int},Int}, Iterable{Int})
    println("   ", rpad(string(X), 28), try TW._same_type_trait(X) catch e; errline(e) end)
end
