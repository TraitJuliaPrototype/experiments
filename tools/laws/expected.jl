# The violations we know, by the rule that produces them. A rule: the finding's ID, what it says, whether a smallest program is an instance
# of it, and a witness: a program with the line that it prints while the fault is there. A violation that no rule takes is new.
# The test reads the law, the question and the shape of the smallest program, so it is an approximation: keep it narrow, and name the law.
struct Rule; id::String; says::String; test::Function; witness::String; prints::String; end

# -- the shape of a case
namesof(x) = names!(Set{Symbol}(), x)
trait(c, n) = (d = find(c.world, n); d !== nothing && d.kind === :trait)
members(c) = unique(c.world.mems[i] for (_, i) in c.hist)
"A parameter of a type in use is bounded by a trait, straight or through another parameter's bound."
bounded(c) = any(d -> any(p -> any(n -> trait(c, n), namesof(p.ub)), d.pars), decs(c))
removed(c) = any(e -> e[1] === :del, c.hist)
"A declared supertrait was declared once more as a membership and taken back."
superlink(c) = any(e -> e[1] === :del && (m = c.world.mems[e[2]]; d = find(c.world, bare(m.member)); d !== nothing && d.kind === :trait && d.super !== nothing), c.hist)
anywhere(f, x) = f(x) || (x isa Expr && any(a -> anywhere(f, a), x.args))
inargs(f, c) = any(a -> anywhere(f, a), c.args)
wheres(x) = x isa Expr ? vcat(x.head === :where ? Par[topar(b) for b in x.args[2:end]] : Par[], (wheres(a) for a in x.args)...) : Par[]
ranges(c) = [p for a in c.args for p in wheres(a) if p.lb !== nothing]
all_(x) = x isa Expr && x.head === :curly && x.args[1] === :All
openall(x) = all_(x) && !isempty(allvars(x))
"The signature's variable stands in two places."
related(c) = c.q in (:call, :applicable) && c.args[1] isa Expr && c.args[1].head === :where
count_(x, v) = x === v ? 1 : x isa Expr ? sum(a -> count_(a, v), x.args; init = 0) : 0
diagonal(c) = related(c) && count(a -> a in VARS, c.args[1].args[1].args[2:end]) > 1

const RULES = [
    Rule("1164", "typejoin does not end at an intersection of traits", (c, a) -> c.law == "answers" && any(x -> x isa Symbol, a) && inargs(all_, c),
        "@trait X; @trait Y; struct S <: Y end; println(typejoin(All{X,Y}, S))", ""),
    Rule("1249", "delete_membership(X, Y) ends the supertrait that Y was declared with", (c, a) -> superlink(c),
        "@trait X; @trait Y <: X; @implement X Y; delete_membership(X, Y); println(Y <: X)", "false"),
    Rule("442", "after a removal, convert(X, v) and a method with a diagonal variable answer as before it", (c, a) -> startswith(c.law, "L4") && removed(c) && (c.q === :convert || diagonal(c)),
        "@trait X; @implement X Int; convert(X, 1); delete_membership(X, Int); println(try typeof(convert(X, 1)) catch; :no end)", "Int64"),
    Rule("934", "after a removal, a method that relates two arguments by a variable answers as before it", (c, a) -> startswith(c.law, "L4") && removed(c) && related(c),
        "@trait X; g(::Type{T}, ::T) where {T} = 1; g(::Any, ::Any) = 0; @implement X Int; g(X, 1); delete_membership(X, Int); println(g(X, 1))", "1"),
    Rule("1227", "== of types asks the memberships; isa Type{T}, a parameter and hash do not", (c, a) -> c.law == "L6.eq" && a[1] == [T, T, F, F, F],
        "@trait X; @implement X Int; println((X == Union{X,Int}, Union{X,Int} isa Type{X}))", "(true, false)"),
    Rule("1254", "a type whose bound no longer holds, or never did, raises as a parameter once a variable stands in it", (c, a) -> c.law == "answers" && c.q === :vec && bounded(c) && a[1] == ["raises TypeError"],
        "@trait X; struct W{T<:X} end; t = W{T} where Int<:T<:Int; println(try Vector{t} catch; :raises end)", "raises"),
    Rule("1247", "typeintersect loses a member that is a tuple type", (c, a) -> c.law == "L1.meet" && any(m -> bare(m.member) === :Tuple, members(c)),
        "@trait X; @implement X Tuple{Int}; println(typeintersect(Tuple{Any}, X))", "Union{}"),
    Rule("1228", "a type is not under its own wrapper by declared types where a membership meets the bound", (c, a) -> bounded(c) && (c.law in ("L5.under", "L5.under0", "L7.join", "L7.join0", "L7.tmerge", "L7.promote", "L1.trans", "L1.trans0", "L1.value", "L2.under", "L2.under0", "L2.above", "L2.above0", "L2.holds", "L3.back", "L1.meet")),
        "@trait X; struct W{T<:X} end; @implement X Int; println(Base.subtype_declared(W{Int}, W))", "false"),
    Rule("1250", "a type, as a value, is in no intersection of traits", (c, a) -> c.law in ("L1.value", "L2.holds", "L1.meet") && !isvalue(c.args[1]) && any(x -> anywhere(all_, x), c.args[2:end]),
        "@trait X; @trait Y <: X; @implement Y Type{Int}; println((Int isa Y, Y <: All{X,Y}, Int isa All{X,Y}))", "(true, true, false)"),
    Rule("1248", "a variable between X and X admits Union{X,S}, the parameter X does not", (c, a) -> c.law in ("L1.trans", "L1.value", "L2.above", "L2.under", "L2.holds", "L1.meet") && !isempty(ranges(c)),
        "@trait X; @implement X Int; println((Vector{Union{X,Int}} <: (Vector{T} where X<:T<:X), Vector{Union{X,Int}} <: Vector{X}))", "(true, false)"),
    Rule("1251", "a type gets a second instance of a trait through another trait", (c, a) -> c.law in ("L1.trans", "L1.value", "L2.holds", "L1.meet") && any(d -> d.kind === :trait && !isempty(d.pars), decs(c)),
        "@trait X; @trait Y{T}; struct S <: Y{Int} end; @implement X S; @implement Y{Float64} X; println((S <: X, X <: Y{Float64}, S <: Y{Float64}))", "(true, true, false)"),
    Rule("1252", "a variable in an intersection of traits: == and <: of such types do not fit together", (c, a) -> inargs(openall, c),
        "@trait X; @trait Y{T}; @implement Y{Int} Int; println((Base.same_type(Y{All{X,Y}}, Y{All{T,X}} where T<:Y), Y{All{X,Int}} <: Y{All{X,Y}}, Y{All{X,Int}} <: (Y{All{T,X}} where T<:Y)))", "(true, false, true)"),
]
# Plain Julia's: what v1.13.2 breaks as well, by its rule. They fail no run.
kinds(c) = inargs(x -> x in (:DataType, :UnionAll), c)
openunion(c) = inargs(x -> x isa Expr && x.head === :curly && x.args[1] === :Union && any(a -> a in VARS, x.args), c)
const PLAINS = [
    Rule("1236", "Type{T} lies under the kind of T, and holds a spelling of T that is of another kind", (c, a) -> kinds(c) && inargs(x -> x isa Expr && x.head === :curly && x.args[1] === :Type, c) || c.law == "L4.old" && c.form in (:sig, :warm) && c.q != :call, "", ""),
    Rule("1255", "types that are == and isa Type{} of each other have two hashes", (c, a) -> c.law == "L6.hash", "", ""),
    Rule("1256", "a compiled call at types or open unions picks another method than the call at top level", (c, a) -> c.law == "L4.old" && related(c), "", ""),
    Rule("join", "typejoin gives the bare wrapper and does not ask its bounds", (c, a) -> c.law in ("L7.join", "L7.join0", "L7.promote", "L7.tmerge"), "", ""),
    Rule("range", "a variable with a lower bound that is not under its upper bound, or equal to it", (c, a) -> !isempty(ranges(c)), "", ""),
    Rule("Type", "Type{T} for a T with a variable of its own is under Type{T'} and not under what that is under", (c, a) -> inargs(x -> x isa Expr && x.head === :curly && x.args[1] === :Type, c), "", ""),
    Rule("union", "a union with a variable in it", (c, a) -> openunion(c) || any(d -> any(p -> p.ub isa Expr && p.ub.args[1] === :Union, d.pars), decs(c)), "", ""),
]
classify(c, a, rules = RULES) = (k = findfirst(r -> r.test(c, a) === true, rules); k === nothing ? "" : rules[k].id)
"Whether the witness still prints what it prints with the fault; `nothing`: not for this build."
function standing(r::Rule)
    f = joinpath(OUT, "witness-$SEED-$(r.id).jl"); write(f, (TRAITS ? "using TraitWorld\n" : ""), join(split(r.witness, "; "), "\n"), "\n"); o = IOBuffer()
    p = run(pipeline(ignorestatus(`timeout -s KILL 20 $CMD $f`); stdout = o, stderr = devnull)); r.prints == "" ? p.termsignal == 9 || p.exitcode == 137 : chomp(String(take!(o))) == r.prints
end
