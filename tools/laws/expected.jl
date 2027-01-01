# The violations we know, by the rule that produces them. A rule: the finding's ID, what it says, whether a smallest program is an instance
# of it, and a witness: a program with the line that it prints while the fault is there (none: it does not end, or the
# session dies). A violation that no rule takes is new.
# The test reads the law, the question and the shape of the smallest program, so it is an approximation: keep it narrow, and name the law.
struct Rule; id::String; says::String; test::Function; witness::String; prints::String; end

# -- the shape of a case
namesof(x) = names!(Set{Symbol}(), x)
trait(c, n) = (d = find(c.world, n); d !== nothing && d.kind === :trait)
members(c) = unique(c.world.mems[i] for (_, i) in c.hist)
"A parameter of a type in use is bounded by a trait, or by another parameter for which a trait stands."
bounded(c) = any(d -> any(p -> any(n -> trait(c, n), namesof(p.ub)), d.pars), decs(c)) || any(d -> any(p -> any(q -> uses(p.ub, q.name), d.pars), d.pars), decs(c)) && inargs(n -> trait(c, n), c)
removed(c) = any(e -> e[1] === :del, c.hist)
"A parameter's bound applies a type that has a bound of its own."
nested(c) = any(d -> any(p -> anywhere(x -> x isa Expr && x.head === :curly && (e = find(c.world, x.args[1]); e !== nothing && any(q -> q.ub !== nothing, e.pars)), p.ub), d.pars), decs(c))
"A declared supertrait was declared once more as a membership and taken back."
superlink(c) = any(e -> e[1] === :del && (m = c.world.mems[e[2]]; d = find(c.world, bare(m.member)); d !== nothing && d.kind === :trait && d.super !== nothing), c.hist)
anywhere(f, x) = f(x) || (x isa Expr && any(a -> anywhere(f, a), x.args))
inargs(f, c) = any(a -> anywhere(f, a), c.args)
wheres(x) = x isa Expr ? vcat(x.head === :where ? Par[topar(b) for b in x.args[2:end]] : Par[], (wheres(a) for a in x.args)...) : Par[]
ranges(c) = [p for a in c.args for p in wheres(a) if p.lb !== nothing]
all_(x) = x isa Expr && x.head === :curly && x.args[1] === :All
openall(x) = all_(x) && !isempty(allvars(x))
"`Type{T}` beside a kind, `DataType` or `UnionAll`."
kindly(c) = inargs(x -> x in (:DataType, :UnionAll), c) && inargs(x -> x isa Expr && x.head === :curly && x.args[1] === :Type, c)
"A wrapper without its parameters stands in an intersection."
wrapperall(c) = inargs(x -> all_(x) && any(a -> a isa Symbol && (d = find(c.world, a); d !== nothing && !isempty(d.pars)), x.args[2:end]), c)
varargs(c) = inargs(x -> x isa Expr && x.head === :curly && x.args[1] === :Vararg, c)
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
    Rule("470", "after a removal, a type whose bound is an application of a type with a bound comes from the cache", (c, a) -> (startswith(c.law, "L4") || c.law == "L3.back") && removed(c) && nested(c),
        "@trait X; struct B{T<:X} end; struct D{T,Q<:Union{Nothing,B{T}}} end; @implement X Int; D{Int,Nothing}; delete_membership(X, Int); println(D{Int,Nothing})", "D{Int64, Nothing}"),
    Rule("1227", "== of types asks the memberships; isa Type{T}, a parameter and hash do not", (c, a) -> c.law == "L6.eq" && a[1] == [T, T, F, F, F],
        "@trait X; @implement X Int; println((X == Union{X,Int}, Union{X,Int} isa Type{X}))", "(true, false)"),
    Rule("1253 added", "code is not compiled again when X gets the member Type{Type{X}}: it keeps the old answer, or the session dies", (c, a) -> c.law == "L4.old" && any(m -> bare(m.member) === :Type && uses(m.member, bare(m.trait)), members(c)),
        "@trait X; struct W{T<:X} end; f() = W{Type{Type{X}}}; try f() catch end; @implement X Type{Type{X}}; println(f())", ""),
    Rule("1253 taken back", "code that made a type with Type{Any}, a member, is not compiled again when the membership is taken back", (c, a) -> c.law == "L4.old" && removed(c) && !related(c) && any(m -> m.member == :(Type{Any}), members(c)),
        "@trait X; struct W{T<:X} end; @implement X Type{Any}; f() = W{Type{Any}} === Int; f(); delete_membership(X, Type{Any}); println(f())", "false"),
    Rule("1254", "a type whose bound no longer holds, or never did, raises as a parameter once a variable stands in it, or in typejoin", (c, a) -> c.law == "answers" && bounded(c) && a[1] == ["raises TypeError"],
        "@trait X; struct W{T<:X} end; t = W{T} where Int<:T<:Int; println(try Vector{t} catch; :raises end)", "raises"),
    Rule("1247", "typeintersect loses a member that is a tuple type", (c, a) -> c.law == "L1.meet" && any(m -> bare(m.member) === :Tuple, members(c)),
        "@trait X; @implement X Tuple{Int}; println(typeintersect(Tuple{Any}, X))", "Union{}"),
    Rule("1228", "a type is not under its own wrapper by declared types where a membership meets the bound", (c, a) -> bounded(c) && (c.law in ("L5.under", "L5.under0", "L7.join", "L7.join0", "L7.tmerge", "L7.promote", "L1.trans", "L1.trans0", "L1.value", "L2.under", "L2.under0", "L2.above", "L2.above0", "L2.holds", "L3.back", "L1.meet")),
        "@trait X; struct W{T<:X} end; @implement X Int; println(Base.subtype_declared(W{Int}, W))", "false"),
    Rule("1273", "what a type gives by being made is given at its own wrapper only: not at the wrapper's supertype, and not to another spelling of the type", (c, a) -> bounded(c) && (c.law in ("L1.trans", "L1.trans0", "L1.value", "L2.under", "L2.under0", "L2.above", "L2.above0", "L2.holds", "L7.join", "L7.join0", "L7.tmerge", "L7.promote", "L3.back", "L1.meet", "L5.under", "L5.under0")),
        "@trait X; abstract type A{T} end; struct W{T<:X} <: A{T} end; @implement X Int; println((Base.subtype_declared(W{Int}, W), Base.subtype_declared(W, A{<:X}), Base.subtype_declared(W{Int}, A{<:X})))", "(true, true, false)"),
    Rule("1236", "Type{T}, a member, lies under the trait, and holds a spelling of T that is no member", (c, a) -> kindly(c) || c.law in ("L1.value", "L2.holds") && !isvalue(c.args[1]) && !any(x -> anywhere(all_, x), c.args) && any(m -> bare(m.member) === :Type, members(c)) && any(x -> anywhere(y -> y isa Expr && y.args[1] === :Type, x), c.args[2:end]),
        "@trait X; @implement X Type{Any}; println(((Union{T,Int} where T) isa Type{Any}, Type{Any} <: X, (Union{T,Int} where T) isa X))", "(true, true, false)"),
    Rule("1250", "a type, as a value, is in no intersection of traits", (c, a) -> !isempty(c.args) && !isvalue(c.args[1]) && (c.law in ("L1.value", "L2.holds", "L1.meet") && any(x -> anywhere(all_, x), c.args[2:end]) || c.law == "L1.meet" && all(x -> x isa Symbol && trait(c, x), c.args[2:end])),
        "@trait X; @trait Y <: X; @implement Y Type{Int}; println((Int isa Y, Y <: All{X,Y}, Int isa All{X,Y}))", "(true, true, false)"),
    Rule("plain range", "plain Julia's, where v1.13.2 cannot be asked: a variable with a lower bound that is not under its upper bound", (c, a) -> (endswith(c.law, "0") || isempty(c.hist)) && any(p -> p.ub !== nothing && p.lb != p.ub, ranges(c)),
        "abstract type A end; abstract type B end; println((Tuple{B} <: (Tuple{T} where B<:T<:A), Tuple{B} <: Tuple{A}))", "(true, false)"),
    Rule("1248", "a variable between X and X admits Union{X,S}, the parameter X does not", (c, a) -> c.law in ("L1.trans", "L1.value", "L2.above", "L2.under", "L2.holds", "L1.meet") && !isempty(ranges(c)),
        "@trait X; @implement X Int; println((Vector{Union{X,Int}} <: (Vector{T} where X<:T<:X), Vector{Union{X,Int}} <: Vector{X}))", "(true, false)"),
    Rule("1252", "an intersection of traits with a variable or a bare wrapper in it: ==, <: and isa do not fit together", (c, a) -> inargs(openall, c) || wrapperall(c),
        "@trait X; @trait Y{T}; @implement Y{Int} Int; println((Base.same_type(Y{All{X,Y}}, Y{All{T,X}} where T<:Y), Y{All{X,Int}} <: Y{All{X,Y}}, Y{All{X,Int}} <: (Y{All{T,X}} where T<:Y)))", "(true, false, true)"),
    Rule("1251", "@implement accepts an instance that its trait does not allow: a second one of a type, or one outside the bound of the trait's parameter", (c, a) -> c.law in ("L1.trans", "L1.value", "L2.holds", "L1.meet") && any(d -> d.kind === :trait && !isempty(d.pars), decs(c)),
        "@trait X; @trait Y{T}; struct S <: Y{Int} end; @implement X S; @implement Y{Float64} X; println((S <: X, X <: Y{Float64}, S <: Y{Float64}))", "(true, true, false)"),
    Rule("1255", "typeintersect overflows the stack where a union of a trait and a variable stands in two parameters, one bounded by the other", (c, a) -> c.law == "answers" && c.q in (:inter, :meet) && a[1] == ["raises StackOverflowError"] && openunion(c),
        "@trait X; abstract type A end; struct W{T, Q<:T} end; println(try typeintersect(W, W{Type{T}, Type{Union{T,X}}} where T<:A) catch e; typeof(e) end)", "StackOverflowError"),
    Rule("1256", "the declared relation asks a membership where it walks up to a supertype with a parameter, and typejoin with it", (c, a) -> c.law == "L7.world" && inargs(x -> x isa Expr && x.head === :where, c),
        "@trait X; abstract type A{T} end; struct S <: A{X} end; @implement X Int; println((Base.subtype_declared(S, A{T} where T>:Int), Base.subtype_declared(A{X}, A{T} where T>:Int)))", "(true, false)"),
    Rule("plain union", "plain Julia's, where v1.13.2 cannot be asked: a union with a variable in it", (c, a) -> c.law in ("L1.value", "L1.trans", "L2.holds", "L2.above", "L2.under", "L1.meet") && openunion(c),
        "println((Vector{<:Int} isa Type{<:AbstractVector}, Vector{<:Int} isa (Type{<:Union{T,Int}} where T<:AbstractVector)))", "(true, false)"),
    Rule("plain vararg", "plain Julia's: the intersection with Tuple{Vararg{T}} bounds T by every element's type, also by one that need not be there", (c, a) -> c.law == "L1.meet" && varargs(c),
        "println((UInt8(1),) isa typeintersect(Tuple{Integer,Vararg{Signed}}, Tuple{Vararg{T}} where T))", "false"),
]
# Plain Julia's: what v1.13.2 breaks as well, by its rule; only 1236 has a finding of its own. They fail no run.
openunion(c) = inargs(x -> x isa Expr && x.head === :curly && x.args[1] === :Union && any(a -> a in VARS, x.args), c)
const PLAINS = [
    Rule("1236", "Type{T} lies under the kind of T, and holds a spelling of T that is of another kind", (c, a) -> kindly(c) || c.law == "L4.old" && c.form in (:sig, :warm) && c.q != :call, "", ""),
    Rule("hash", "types that are == and isa Type{} of each other have two hashes", (c, a) -> c.law == "L6.hash", "", ""),
    Rule("call", "a compiled call at types or open unions picks another method than the call at top level", (c, a) -> c.law == "L4.old" && related(c), "", ""),
    Rule("vararg", "the intersection with Tuple{Vararg{T}} bounds T by every element's type, also by one that need not be there", (c, a) -> c.law == "L1.meet" && varargs(c), "", ""),
    Rule("join", "typejoin gives the bare wrapper and does not ask its bounds", (c, a) -> c.law in ("L7.join", "L7.join0", "L7.promote", "L7.tmerge"), "", ""),
    Rule("range", "a variable with a lower bound that is not under its upper bound, or equal to it", (c, a) -> !isempty(ranges(c)), "", ""),
    Rule("Type", "Type{T} for a T with a variable of its own is under Type{T'} and not under what that is under", (c, a) -> inargs(x -> x isa Expr && x.head === :curly && x.args[1] === :Type, c), "", ""),
    Rule("union", "a union with a variable in it", (c, a) -> openunion(c) || any(d -> any(p -> p.ub isa Expr && p.ub.args[1] === :Union, d.pars), decs(c)), "", ""),
]
"Findings repaired on `next`. Their rules stay, to name the fault on an older build; where a witness shows the fault again, the run fails."
const REPAIRED = ["1164", "1228", "1247", "1248", "1249", "1250", "1253 added", "1253 taken back", "1256"]
state(id, stands, listed = 0) = stands ? (id in REPAIRED ? "BACK: it is repaired on next, and its witness shows it again" : "stands") : "gone: its witness in expected.jl answers otherwise" * (listed > 0 ? "; $listed programs of its shape are listed as new" : "")
"The rule that takes a case: the first whose fault this build has (`stands`); else the first whose fault is gone."
function classify(c, a, rules = RULES, stands = STANDS)
    ids = [r.id for r in rules if r.test(c, a) === true]; k = findfirst(id -> get(stands, id, true), ids); isempty(ids) ? "" : ids[k === nothing ? 1 : k]
end
const STANDS = Dict{String,Bool}()      # rule => whether its witness still shows the fault
"Whether the witness still prints what it prints with the fault; `nothing`: not for this build."
standing(r::Rule) = (a = alone(CMD, joinpath(OUT, "witness-$SEED-$(r.id).jl"), (TRAITS ? "using TraitWorld\n" : "") * join(split(r.witness, "; "), "\n") * "\n", 20); r.prints == "" ? a isa Symbol : a == [r.prints])
