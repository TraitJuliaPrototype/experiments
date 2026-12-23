# t561 (findings 579, 580): code that rests on "the type is not in Q" ends whichever way a membership comes about, and is valid at load while none does.
#     absence.jl session          compiled in the session, then the membership
#     absence.jl write <dir>      the packages AbsT (the types), AbsU and AbsV (the callers, compiled, twice), AbsJ (the memberships), a module per row
#     absence.jl images <step>... a step is AbsU, AbsV, AbsJ or `late` (the memberships in the session)
# Each row: a name, the types and what is declared early, the caller's argument type, a value, the memberships that come late.
const K = "struct B; end; struct C; end; abstract type AbsA end; struct CA <: AbsA; end; abstract type AbsB end; struct CB <: AbsB; end; struct Bx{T}; end; @trait Q; "
const M = [("B", "B", "B()", ""), ("CB", "Base.RefValue{AbsB}", "Ref{AbsB}(CB())", "[]"), ("Type{Int}", "Base.RefValue{Type}", "Ref{Type}(Int)", "[]"),
           ("Bx{Int}", "Bx{Int}", "Bx{Int}()", "")]
const ROWS = Any[]
for (m, a, v, d) in M
    add(name, early, late, held = true) = push!(ROWS, ("$name, $(d == "" ? m : a)", K * early, a, v, d, late, held))
    add("joins Q", "", "@implement Q $m")
    add("joins a subset of Q by definition", "@trait R <: Q", "@implement R $m")
    add("joins a set declared in Q", "@trait R; @implement Q R", "@implement R $m")
    add("joins a set two below Q", "@trait P <: Q; @trait R; @implement P R", "@implement R $m")
    add("joins a parametric subset of Q", "@trait R{T} <: Q", "@implement R{Int} $m")
    add("its set joins Q", "@trait R; @implement R $m", "@implement Q R")
    add("its set joins a subset of Q", "@trait P <: Q; @trait R; @implement R $m", "@implement P R")
    add("its set joins Q, then it the set", "@trait R", "@implement Q R; @implement R $m")
    add("Q has a disjoint abstract type", "@implement Q AbsA", "@implement Q $m")
    add("a disjoint abstract type joins Q", "", "@implement Q AbsA", false)
    add("a disjoint one joins a subset of Q", "@trait R <: Q", "@implement R AbsA", false)
end
fam(name, early, late, held = true) = push!(ROWS, (name, K * early, "Bx{Int}", "Bx{Int}()", "", late, held))
fam("its family joins Q", "", "@implement Q Bx{T} where {T}")
fam("its family, bounded, joins Q", "", "@implement Q Bx{T} where {T<:Integer}")
fam("its family joins Q at a union", "", "@implement Q Bx{T} where {T<:Union{Int,String}}")
fam("its family joins a subset at a union", "@trait R <: Q", "@implement R Bx{T} where {T<:Union{Int,String}}")
fam("its family joins Q under a set", "@trait R; @implement R Int", "@implement Q Bx{T} where {T<:R}")
fam("its family joins under a set, then Int", "@trait R", "@implement Q Bx{T} where {T<:R}; @implement R Int")
fam("two families of it join, neither narrower", "", "@implement Q Bx{T} where {T<:Integer}; @implement Q Bx{T} where {T<:Union{Int,String}}")
fam("the family at others joins Q", "", "@implement Q Bx{T} where {T<:AbstractString}", false)
push!(ROWS, ("its abstract type joins Q, CB", K, "CB", "CB()", "", "@implement Q AbsB", true))
push!(ROWS, ("its abstract type joins a subset, CB", K * "@trait R <: Q", "CB", "CB()", "", "@implement R AbsB", true))
push!(ROWS, ("its abstract type joins Q, AbsB", K, "Base.RefValue{AbsB}", "Ref{AbsB}(CB())", "[]", "@implement Q AbsB", true))
push!(ROWS, ("a type above joins Q, Ref{AbsB}", K * "abstract type Up end; abstract type Lo <: Up end; struct CL <: Lo; end", "Base.RefValue{Lo}", "Ref{Lo}(CL())", "[]", "@implement Q Up", true))
push!(ROWS, ("a tuple of it, B", K, "Tuple{B,Int}", "(B(), 1)", "[1]", "@implement Q B", true))
types(i) = ROWS[i][2]; caller(i) = "f(x) = x$(ROWS[i][5]) isa Q; precompile(f, ($(ROWS[i][3]),))"
const NAMES = "import AbsT.R#: " * "B, C, AbsA, CA, AbsB, CB, Bx, Q"
names_(i) = replace(NAMES, "#" => i) * join([", $n" for n in ("R", "P", "Up", "Lo", "CL") if occursin(Regex("(trait|type|struct) $n\\b"), types(i))])
if ARGS[1] == "write"
    pkg(p, body) = (mkpath(joinpath(ARGS[2], p, "src")); write(joinpath(ARGS[2], p, "src", p * ".jl"), "module $p\nusing TraitWorld\n" * body * "\nend\n"))
    pkg("AbsT", join(["module R$i; using TraitWorld; $(types(i)); end" for i in eachindex(ROWS)], "\n"))
    for u in ("AbsU", "AbsV"); pkg(u, "using AbsT\n" * join(["module R$i; using TraitWorld; $(names_(i)); $(caller(i)); end" for i in eachindex(ROWS)], "\n")); end
    pkg("AbsJ", "using AbsT\n" * join(["module R$i; using TraitWorld; $(names_(i)); $(ROWS[i][6]); end" for i in eachindex(ROWS)], "\n"))
    exit()
end
using TraitWorld
isabs(s) = (u = Base.unwrap_unionall(s); u isa DataType && u.name === Tuple.name && length(u.parameters) == 3 && u.parameters[1] === typeof(Core.implements))
code(f) = (ci = nothing; for m in methods(f), mi in Base.specializations(m); isdefined(mi, :cache) && (ci = mi.cache); end; ci)
relies(ci) = any(i -> ci.edges[i-1] === 0 && isabs(ci.edges[i]), 2:length(ci.edges))
bad = 0; n = 0; relied = 0; kept = 0; dropped = 0
function look(T, U, i, held, when; fresh = false)     # is the code still valid, and is the answer right?
    f = Base.invokelatest(getfield, U, :f); x = Core.eval(T, Meta.parse(ROWS[i][4])); ci = Base.invokelatest(code, f); valid = ci !== nothing && ci.max_world == typemax(UInt)
    r = Base.invokelatest(f, x); global n += 1; note = ""
    r === held || (global bad += 1; note *= "  WRONG $r")
    ci !== nothing && relies(ci) ? (global relied += 1) : fresh && when == "before" && (note *= "  names no pair")
    fresh && !held && (valid ? (global kept += 1) : (global dropped += 1; note *= "  DROPPED"))
    note == "" || println("  ", rpad(ROWS[i][1], 62), when, note)
end
late(i, T) = Core.eval(T, Meta.parse("begin; $(ROWS[i][6]); end"))
if ARGS[1] == "session"
    for i in eachindex(ROWS)
        T = Core.eval(Main, Meta.parse("module S$i; using TraitWorld; $(types(i)); $(caller(i)); end"))
        look(T, T, i, false, "before"; fresh = true); late(i, T); look(T, T, i, ROWS[i][7], "after"; fresh = true)
    end
else
    using AbsT; joined = false; Us = Module[]
    for s in ARGS[2:end]
        s in ("AbsU", "AbsV") ? push!(Us, Base.require(Main, Symbol(s))) : (global joined = true; s == "AbsJ" ? Base.require(Main, :AbsJ) : foreach(i -> late(i, getfield(AbsT, Symbol(:R, i))), eachindex(ROWS)))
        for U in Us, i in eachindex(ROWS); R = Symbol(:R, i); look(getfield(AbsT, R), getfield(U, R), i, joined && ROWS[i][7], "$U after $s"; fresh = true); end
    end
end
println(rpad(join(ARGS, " "), 26), "asked ", n, ", wrong ", bad, ", code that names a pair ", relied, "; where nothing joined: kept ", kept, ", dropped ", dropped)
