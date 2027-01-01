# The laws as questions. A `Case` is one instance of a law: a world, a history of memberships, and the types and values it is asked at.
# `script` turns it into the steps of a program; `broken` judges the answers. What the bulk check of worker.jl finds is stated here again,
# so that each violation is asked a second time, alone.
struct Case; law::AbstractString; world::World; hist::Vector{Tuple{Symbol,Int}}; args::Vector{Any}; q::Symbol; form::Symbol; at::Int; end
Case(law, w, hist, args) = Case(law, w, hist, args, :none, :none, 0)
"What the build offers: the relation by declared types has a name in Base from `tjoin` on."
mutable struct Build; traits::Bool; declared::Bool; end
const BUILD = Build(true, true)
same(a, b) = BUILD.declared ? :(Base.same_type($a, $b)) : :($a == $b)
decl(a, b) = :(Base.subtype_declared($a, $b))
tmerge(a, b) = :(Base.Compiler.tmerge(Base.Compiler.JLTypeLattice(), $a, $b))
T, F = "true", "false"
allsame(a) = all(==(a[1]), a)
# law => (what it says, the questions at the arguments, when the answers break it)
const STATIC = Dict{String,Any}(
    "L1.value" => ("v isa A and A <: B give v isa B", (v, A, B) -> [:($v isa $A), :($A <: $B), :($v isa $B)], a -> a == [T, T, F]),
    "L1.typeof" => ("typeof(v) <: A and v isa A agree", (v, A) -> [:(typeof($v) <: $A), :($v isa $A)], a -> !allsame(a)),
    "L1.meet" => ("a value in A and in B is in typeintersect(A, B)", (v, A, B) -> [:($v isa $A), :($v isa $B), :($v isa typeintersect($A, $B))], a -> a == [T, T, F]),
    "L1.refl" => ("A <: A", A -> [:($A <: $A)], a -> a != [T]),
    "L1.trans" => ("A <: B and B <: C give A <: C", (A, B, C) -> [:($A <: $B), :($B <: $C), :($A <: $C)], a -> a == [T, T, F]),
    "L1.refl0" => ("A is under A, by declared types", A -> [decl(A, A)], a -> a != [T]),
    "L1.trans0" => ("A under B and B under C give A under C, by declared types", (A, B, C) -> [decl(A, B), decl(B, C), decl(A, C)], a -> a == [T, T, F]),
    "L1.contains" => ("what holds by declared types holds", (A, B) -> [decl(A, B), :($A <: $B)], a -> a == [T, F]),
    "L2.same" => ("two spellings are one type", (A, B) -> [same(A, B)], a -> a != [T]),
    "L2.under" => ("two spellings lie under the same types", (A, B, C) -> [same(A, B), :($A <: $C), :($B <: $C)], a -> a[1] == T && a[2] != a[3]),
    "L2.above" => ("two spellings lie above the same types", (A, B, C) -> [same(A, B), :($C <: $A), :($C <: $B)], a -> a[1] == T && a[2] != a[3]),
    "L2.holds" => ("two spellings hold the same values", (v, A, B) -> [same(A, B), :($v isa $A), :($v isa $B)], a -> a[1] == T && a[2] != a[3]),
    "L2.under0" => ("two spellings lie under the same types, by declared types", (A, B, C) -> [same(A, B), decl(A, C), decl(B, C)], a -> a[1] == T && a[2] != a[3]),
    "L2.above0" => ("two spellings lie above the same types, by declared types", (A, B, C) -> [same(A, B), decl(C, A), decl(C, B)], a -> a[1] == T && a[2] != a[3]),
    "L5.under" => ("an application lies under its wrapper", (A, B) -> [:($A <: $B)], a -> a != [T]),
    "L5.under0" => ("an application lies under its wrapper, by declared types", (A, B) -> [decl(A, B)], a -> a != [T]),
    "L6.eq" => ("==, isequal, Type{T} and a type parameter agree", (A, B) -> [:($A == $B), :(isequal($A, $B)), :($A isa Type{$B}), :($B isa Type{$A}), :(Vector{$A} == Vector{$B})], a -> !allsame(a)),
    "L6.hash" => ("types that are one have one hash and are one key", (A, B) -> [:($A isa Type{$B}), :(hash($A) == hash($B)), :(haskey(Dict{Any,Int}($B => 1), $A))], a -> (a[1] == T) != (a[2] == a[3] == T)),
    "L6.method" => ("a method at Type{A} takes B where B isa Type{A}", (A, B) -> [:($B isa Type{$A}), :(g($B) == 1)], a -> !allsame(a)),
    "L7.join" => ("typejoin is above both", (A, B) -> [:($A <: typejoin($A, $B)), :($B <: typejoin($A, $B))], a -> a != [T, T]),
    "L7.join0" => ("typejoin is above both, by declared types", (A, B) -> [decl(A, :(typejoin($A, $B))), decl(B, :(typejoin($A, $B)))], a -> a != [T, T]),
    "L7.promote" => ("promote_typejoin is above both", (A, B) -> [:($A <: Base.promote_typejoin($A, $B)), :($B <: Base.promote_typejoin($A, $B))], a -> a != [T, T]),
    "L7.tmerge" => ("inference's join is above both", (A, B) -> [:($A <: $(tmerge(A, B))), :($B <: $(tmerge(A, B)))], a -> a != [T, T]),
    "L7.map" => ("the element type that map works out holds both", (a, b) -> [:($a isa eltype(map(identity, Any[$a, $b]))), :($b isa eltype(map(identity, Any[$a, $b])))], a -> a != [T, T]),
)
# The laws over a history of memberships: what is asked, and when it is broken. `q`: one of QUESTIONS.
const TIMED = Dict{String,String}(
    "L3.grow" => "a membership added turns no yes into no", "L3.back" => "memberships taken back give the answers from before",
    "L4.old" => "code compiled earlier answers as the question in a fresh session with the same memberships", "L4.ref" => "the answer is a fresh session's with the same memberships",
    "L7.world" => "typejoin does not depend on the memberships")
const QUESTIONS = Dict{Symbol,Any}(
    :isa => (v, A) -> :($v isa $A), :sub => (A, B) -> :($A <: $B), :eq => (A, B) -> :($A == $B), :type => (A, B) -> :($A isa Type{$B}), :join => (A, B) -> :(typejoin($A, $B)),
    :app => A -> A, :vec => A -> curly(:Vector, A), :meets => (A, B) -> :(typeintersect($A, $B) !== Union{}), :above => (A, B) -> :(($A <: typejoin($A, $B)) & ($B <: typejoin($A, $B))), :joined => (A, B) -> :(typejoin($A, $B) !== Any), :decl => decl, :call => (sig, a...) -> Expr(:call, :g, a...), :applicable => (sig, a...) -> Expr(:call, :applicable, :g, a...),
    :convert => (A, v) -> :(typeof(convert($A, $v))), :assert => (v, A) -> :(typeof($v::$A)), :map => (a, b) -> :(eltype(map(identity, Any[$a, $b]))), :meet => (v, A, B) -> :($v isa typeintersect($A, $B)),
    :same => same, :inter => (A, B) -> :(typeintersect($A, $B)), :promote => (A, B) -> :(Base.promote_typejoin($A, $B)), :tmerge => tmerge, :hash => (A, B) -> :(haskey(Dict{Any,Int}($B => 1), $A)))
"The places of a question that hold values, which a compiled function may take as arguments."
valueargs(q, args) = q in (:isa, :assert, :meet) ? [1] : q === :convert ? [2] : q in (:map, :sub, :eq, :type, :join, :inter, :promote, :tmerge, :hash, :same, :decl) ? [1, 2] : q in (:call, :applicable) ? collect(2:length(args)) : Int[]
"`g` at a signature written as a tuple type, above `g` at `Any`."
function methodlines(sig)
    b, ps = sig isa Expr && sig.head === :where ? (sig.args[1], sig.args[2:end]) : (sig, Any[]); n = length(b.args) - 1
    [string("g(", join(("::$(a)" for a in b.args[2:end]), ", "), ")", isempty(ps) ? "" : " where {" * join(ps, ", ") * "}", " = 1"), string("g(", join(("::Any" for _ in 1:n), ", "), ") = 0")]
end
methodlines2(sig) = (l = methodlines(sig); l[1] == replace(l[2], "= 0" => "= 1") ? l[2:2] : l)

names!(s, x) = (x isa Symbol ? push!(s, x) : x isa Expr && foreach(a -> names!(s, a), x.args); s)
"The declarations the case uses, in order."
function decs(c::Case)
    s = Set{Symbol}(); foreach(a -> names!(s, a), c.args)
    for (_, i) in c.hist; m = c.world.mems[i]; names!(s, m.trait); names!(s, m.member); foreach(p -> (names!(s, p.ub); names!(s, p.lb)), m.pars); end
    out = Dec[]; for d in reverse(c.world.decs); d.name in s || continue; push!(out, d); names!(s, d.super); foreach(p -> (names!(s, p.ub); names!(s, p.lb)), d.pars); end
    reverse(out)
end
hist(c, h = c.hist) = [e === :add ? text(c.world.mems[i]) : deltext(c.world.mems[i]) for (e, i) in h]
"The memberships in force after a history, in the order they came; `nothing` where the history makes no sense."
function inforce(h)
    f = Int[]; for (e, i) in h; (e === :add) == (i in f) && return nothing; e === :add ? push!(f, i) : filter!(!=(i), f); end; f
end
"The programs of a case: one, or two where a fresh session is asked too. A step is (:do, text) or (:ask, expression)."
function script(c::Case)
    base = Any[(:do, l) for d in decs(c) for l in text(d)]; H = Any[(:do, l) for l in hist(c)]
    if haskey(STATIC, c.law) || c.law in ("answers", "compare")
        c.law == "L6.method" && append!(base, Any[(:do, l) for l in methodlines(curly(:Tuple, curly(:Type, c.args[1])))])
        asks(xs) = c.law in ("answers", "compare") ? Any[(:ask, QUESTIONS[c.q](xs...))] : Any[(:ask, e) for e in STATIC[c.law][2](xs...)]
        c.form === :kept || c.law in ("answers", "compare") || return [vcat(base, H, asks(c.args))]
        k = findlast(e -> e[1] === :add, c.hist); k = k === nothing ? 0 : k; ns = [Symbol(:t, i) for i in eachindex(c.args)]
        return [vcat(base, H[1:k], Any[(:do, "$n = $a") for (n, a) in zip(ns, c.args)], H[k+1:end], asks(ns))]
    end
    c.q in (:call, :applicable) && append!(base, Any[(:do, l) for l in methodlines2(c.args[1])])
    e = QUESTIONS[c.q](c.args...)
    each(h) = reduce(vcat, Any[Any[x, (:ask, e)] for x in h]; init = Any[]); asked = c.form === :asked      # `:asked`: the question is asked after every step
    c.law == "L4.ref" && return [asked ? vcat(base, (:ask, e), each(H)) : vcat(base, H, (:ask, e)), vcat(base, Any[(:do, text(c.world.mems[i])) for i in inforce(c.hist)], (:ask, e))]
    c.law in ("L3.back", "L7.world") && return [asked ? vcat(base, (:ask, e), each(H)) : vcat(base, (:ask, e), H, (:ask, e))]
    c.law == "L3.grow" && return [vcat(base, H[1:end-1], (:ask, e), H[end:end], (:ask, e))]
    f, call = compiled(c, :f); u = warmup(c, :f); old = vcat(base, H[1:c.at], (:do, f), u === nothing ? [] : [(:do, u)], (:ask, call), reduce(vcat, Any[Any[h, (:ask, call)] for h in H[c.at+1:end]]; init = Any[]))
    isempty(c.hist) ? [vcat(old, (:ask, e))] : [old, vcat(base, Any[(:do, text(c.world.mems[i])) for i in inforce(c.hist)], (:ask, e))]
end
"The question as a function: the values written in it (`:lit`), taken as arguments (`:arg`), or read from a `Ref{Any}` (`:ref`). A value may stand behind an assertion, `v::T`: then the code knows `T` of it; with `:sig` the function's signature says it, and with `:warm` the
function has run before, at the type that `v::Type{T}` names."
function compiled(c, f, g = :g)
    vs = c.form === :lit ? Int[] : valueargs(c.q, c.args); a = copy(c.args); ns = [Symbol(:x, i) for i in vs]
    val(x) = x isa Expr && x.head === :(::) ? x.args[1] : x; typ(x, y) = x isa Expr && x.head === :(::) ? Expr(:(::), y, x.args[2]) : y
    sig = c.form in (:sig, :warm); ps = Any[sig ? typ(a[i], n) : n for (n, i) in zip(ns, vs)]; for (n, i) in zip(ns, vs); a[i] = sig ? n : typ(a[i], c.form === :ref ? :($n[]) : n); end
    string(Expr(:call, f, ps...), " = ", subst(QUESTIONS[c.q](a...), Dict{Symbol,Any}(:g => g))), Expr(:call, f, (c.form === :ref ? :(Ref{Any}($(val(c.args[i])))) : val(c.args[i]) for i in vs)...)
end
"The call at the types that the assertions name, for `:warm`; `nothing` where there are none."
function warmup(c, f)
    c.form === :warm || return nothing; named(x) = x isa Expr && x.head === :(::) && !isvalue(x.args[1]) && x.args[2] isa Expr && x.args[2].args[1] === :Type && !(x.args[2].args[2] isa Expr && x.args[2].args[2].head === :<:)
    vs = valueargs(c.q, c.args); any(i -> named(c.args[i]), vs) || return nothing
    string(Expr(:call, f, (named(c.args[i]) ? c.args[i].args[2].args[2] : isvalue(c.args[i]) && c.args[i] isa Expr && c.args[i].head === :(::) ? c.args[i].args[1] : c.args[i] for i in vs)...))
end
"Whether old code's answer differs from the question's: with the type in the signature, a value outside it is no method rather than a failed assertion."
differ(form, a, b) = a != b && !(form in (:sig, :warm) && startswith(a, "raises") && startswith(b, "raises"))
"Whether the answers (a vector per program) break the law."
function broken(c::Case, ans)
    any(a -> any(startswith("raises UndefVar"), a), ans) && return false      # (an edit left a name out)
    c.law == "answers" && return startswith(ans[1][1], "raises")
    haskey(STATIC, c.law) && return !any(startswith("raises"), ans[1]) && STATIC[c.law][3](ans[1])      # (a type that cannot be made breaks nothing)
    a = ans[1]
    c.law == "L7.world" && any(startswith("raises"), a) && return false      # (a type that cannot be made yet)
    c.law == "L4.ref" ? a[end] != ans[2][end] : c.law == "L4.old" ? differ(c.form, isempty(c.hist) ? a[end-1] : a[end], ans[end][end]) : c.law == "L3.grow" ? a[1] == T && a[2] != T : a[1] != a[end]
end
says(law) = haskey(STATIC, law) ? STATIC[law][1] : get(TIMED, law, "every question at types that can be made ends, raises nothing and ends no session")
"The program as a user runs it. `ans`: the answers, written beside the questions. `inmodule`: as a module `C`, as worker.jl asks it: a union's members stand in the order of their modules' names, so there an answer may differ."
function program(c::Case, k = 1; ans = nothing, inmodule = false)
    s = script(c)[k]; io = IOBuffer(); inmodule && println(io, "module C"); BUILD.traits && println(io, "using TraitWorld"); j = 0
    for (kind, x) in s
        kind === :do && (println(io, x); continue)
        j += 1; a = ans === nothing ? "" : ans[k] isa Symbol ? (ans[k] === :hang ? "does not end" : "the session dies") : ans[k][j]
        e = startswith(a, "raises") || ans === nothing && !haskey(STATIC, c.law) ? "try $x catch e; \"raises \$(nameof(typeof(e)))\" end" : string(x)
        println(io, "println(", e, ")", a == "" ? "" : "   # $a")
    end
    inmodule && println(io, "end")
    String(take!(io))
end

"""
The case with no trait in it, which v1.13.2 is asked, to tell plain Julia's violations from ours: a trait becomes an abstract type, and a
membership in force when the question is asked a declared supertype, where the type has none. A law about the declared relation is asked with no
membership and no supertrait, which that relation does not know: a type that only a membership admits cannot be made then, and its violation is ours. So is every law with `members` false: `typejoin` asks the declared types. `nothing`: a violation that needs a history.
"""
function analog(c::Case, members = true)
    zero = endswith(c.law, "0") || !members; c.law == "L1.contains" && return nothing; haskey(TIMED, c.law) && (c.law != "L4.old" || !isempty(c.hist) || c.q === :decl) && return nothing
    ds = [Dec(d.kind === :trait ? :abstract : d.kind, d.name, d.pars, zero && d.kind === :trait ? nothing : d.super, false) for d in c.world.decs]
    for i in (zero ? Int[] : inforce(c.hist)); m = c.world.mems[i]; n = bare(m.member); k = findfirst(d -> d.name === n && d.super === nothing, ds); k === nothing && continue
        t = findfirst(d -> d.name === bare(m.trait), ds); d = ds[k]; isempty(d.pars) == (m.member isa Symbol) || continue
        m.member isa Symbol || all(a -> a isa Symbol, m.member.args[2:end]) || continue
        sub = m.member isa Symbol ? Dict{Symbol,Any}() : Dict{Symbol,Any}(a => p.name for (a, p) in zip(m.member.args[2:end], d.pars))
        new = Dec(d.kind, d.name, d.pars, subst(m.trait, sub), false); t < k ? (ds[k] = new) : d.kind === :struct && !isempty(ds) && (deleteat!(ds, k); insert!(ds, t, new))
    end
    Case(endswith(c.law, "0") ? chop(c.law) : c.law, World(ds, Mem[]), Tuple{Symbol,Int}[], c.args, c.q, c.law in ("answers", "L4.old") ? c.form : :none, 0)
end
hastrait(c) = !isempty(c.hist) || any(d -> d.kind === :trait, decs(c))
