# Does a rule for `T` let a call in?  (E-1036; the rules: `formal/README.md` §10, `writeup/plans/2026-12-26-unions.md` §11.)
# None of the rules is built. This file answers for each, from a method's signature, its bounds, the trait's contract and today's check:
#   D = Rules.decide(rule, methods)            which variables are one type under the rule, and why; for S and O also where the author has to annotate
#   Rules.lets_in(D, f, types)                 whether the call finds a method, and if not, which part of the rule says so
#   Rules.line_passes(m, tt)                   B': whether the call, read at its own types and through the methods it goes through, passes the check
# The rules: `today`; `B` (B': as today at dispatch, and the line of a checked caller is read at the call's types); `C` (C': every variable with a name is one
# type); `Ci` (one type where the body needs it, in silence); `S` (the trait states it, or the author annotates); `O` (the trait's operations say it, or the author).
# The cases that hold it to the Lean model: cases.jl, Cases.lean.
module Rules
using TraitWorld
const TW = TraitWorld; const B = TW.Bounds
Base.@kwdef struct Rule
    name::Symbol
    always::Bool = false              # every named variable is one type
    says::Symbol = :nobody            # which traits say that a `T` under them is one type: nobody, stated, operations
    need::Bool = false                # a variable is open only where the method's check passes with it open
    boxes::Symbol = :all              # which boxes are in their trait: all, selfalone (rule 1 of the unions note, §8), unlessone
    members::Bool = false             # a family is a member at a union only where its methods take one (formal/README.md §9)
end
const RULES = Dict(r.name => r for r in (
    Rule(name = :today), Rule(name = :B),
    Rule(name = :C, always = true, boxes = :selfalone, members = true),
    Rule(name = :Ci, need = true, boxes = :selfalone, members = true),
    Rule(name = :S, says = :stated, need = true, boxes = :unlessone, members = true),
    Rule(name = :O, says = :operations, need = true, boxes = :unlessone, members = true)))

mutable struct Decision
    rule::Rule
    stated::Vector{Any}               # the traits that state it (S)
    bystruct::Bool                    # the bound that only a struct or a trait's parameter states counts (1371, the other reading)
    annotated::Any                    # (method, variable) -> whether its author annotated it
    vars::IdDict{Method,Vector{Pair{Symbol,Any}}}
    closed::IdDict{Method,Dict{Symbol,Symbol}}    # a variable that is one type => always, bound, annotated, need
    open::IdDict{Method,Vector{Symbol}}
    order::Vector{Method}
    readings::Dict{Tuple{Method,Vector{Symbol}},B.UnionReading}
    U::B.UnionCheck
end
const STATED = Any[Base.Additive, Base.Comparable, Base.Bounded]
# `share`: another decision, whose readings of the methods are taken over (what the check finds in a method read at given open variables is no matter of the rule)
Decision(rule::Rule; stated = STATED, bystruct = false, annotated = written_annotation, share = nothing) =
    Decision(rule, stated, bystruct, annotated, share === nothing ? IdDict{Method,Vector{Pair{Symbol,Any}}}() : share.vars, IdDict{Method,Dict{Symbol,Symbol}}(), IdDict{Method,Vector{Symbol}}(), Method[],
             share === nothing ? Dict{Tuple{Method,Vector{Symbol}},B.UnionReading}() : share.readings, share === nothing ? B.UnionCheck() : share.U)

# --- what a trait says ------------------------------------------------------------------------------------------------
istrait(@nospecialize X) = X isa Type && (u = Base.unwrap_unionall(X); u isa DataType && (TW._is_all(X) || ccall(:jl_is_open_set, Cint, (Any,), u) != 0))
mentions_self(x) = x === :Self || (x isa Expr && any(mentions_self, x.args))
at_type(x) = x isa Expr && x.head === :curly && x.args[1] === :Type && mentions_self(x)
# an operation that has `Self` at two places or at the type: a plain result `Self` beside the receiver counts (the model's O), and `Self` inside another argument
two_places(op) = any(i -> at_type(op.args[i].second) || (i != op.receiver && mentions_self(op.args[i].second)), eachindex(op.args)) || op.result === :Self
args_alone(op) = !any(i -> at_type(op.args[i].second) || (i != op.receiver && mentions_self(op.args[i].second)), eachindex(op.args))
function above(@nospecialize(X), out = Any[])        # the trait and its supertraits, each bare
    u = Base.unwrap_unionall(X)
    if TW._is_all(X); foreach(c -> above(c, out), (Base.unwrap_unionall(u.parameters[1])::DataType).parameters); return out; end
    u.name.wrapper in out && return out
    push!(out, u.name.wrapper)
    for s in ccall(:jl_supertrait_instances, Any, (Any,), u)::Vector{Any}; above(s, out); end
    return out
end
operations(@nospecialize X) = [(Y, op) for Y in above(X) for op in (c = TW.contract(Y); c === nothing ? () : c.operations)]
says_one(D::Decision, @nospecialize X) = istrait(X) && (D.rule.says === :stated ? any(Y -> X <: Y, D.stated) : D.rule.says === :operations && any(t -> two_places(t[2]), operations(X)))
self_alone(@nospecialize X) = all(t -> args_alone(t[2]), operations(X))

# --- which variables are one type ---------------------------------------------------------------------------------------
named(n::Symbol) = !startswith(string(n), '#') && !startswith(string(n), "_")
# the line of a method's text, `@enforce_concrete_only T …`
function written_annotation(m::Method, v::Symbol)
    f = string(m.file); isfile(f) || (f = get(SOURCES, f, "")); isfile(f) || return false
    ls = readlines(f); 1 <= m.line <= length(ls) || return false
    x = match(r"@enforce_concrete_only ((?:\w+ )+)", ls[m.line])
    return x !== nothing && string(v) in split(x[1])
end
const SOURCES = Dict{String,String}()                # a file read by `include_string` => where it is
# the bounds that the structs and traits around a variable state for it
function stated_bounds(v::TypeVar, @nospecialize(p), out = Any[])
    if p isa Union; stated_bounds(v, p.a, out); stated_bounds(v, p.b, out)
    elseif p isa UnionAll; stated_bounds(v, p.var.ub, out); stated_bounds(v, p.body, out)
    elseif p isa Core.TypeofVararg; isdefined(p, :T) && stated_bounds(v, p.T, out)
    elseif p isa DataType
        w = p.name.wrapper
        for q in p.parameters
            w isa UnionAll && q === v && w.var.ub !== Any && push!(out, w.var.ub)
            w isa UnionAll && (w = w.body)
            stated_bounds(v, q, out)
        end
    end
    return out
end
function var_of(m::Method, n::Symbol)
    s = signature(m)
    while s isa UnionAll; s.var.name === n && return s.var; s = s.body; end
end
signature(m::Method) = B.is_kwcall(m) && B.keywords(m) !== nothing ? B.keywords(m).sig : m.sig
bounds_of(D, m, n) = (v = var_of(m, n); b = Any[v.ub]; D.bystruct && (s = signature(m); stated_bounds(v, Base.unwrap_unionall(s), b)); b)
variables(D::Decision, m::Method) = get!(() -> B.union_vars(D.U, m), D.vars, m)
function start!(D::Decision, m::Method)
    haskey(D.closed, m) && return D
    c = D.closed[m] = Dict{Symbol,Symbol}()
    for (n, _) in variables(D, m)
        D.rule.always && named(n) && (c[n] = :always; continue)
        any(b -> says_one(D, b), bounds_of(D, m, n)) && (c[n] = :bound; continue)
        D.rule.says !== :nobody && D.annotated(m, n) && (c[n] = :annotated)
    end
    D.open[m] = Symbol[n for (n, _) in variables(D, m) if !haskey(c, n)]
    D.rule.need && B.passes_alone(D.U, m) && push!(D.order, m)
    return D
end
# the calls of a reading that give several types to a named variable of a checked method. As `Bounds.union_needs!`, which passes over a call with keywords
# (finding 1372): that is a call of `Core.kwcall`, whose method is none of the package's own. Here it counts for the method it belongs to.
function plain_call(@nospecialize sig)
    u = Base.unwrap_unionall(sig)
    (u isa DataType && length(u.parameters) >= 3 && u.parameters[1] === typeof(Core.kwcall)) || return sig
    return Base.rewrap_unionall(Tuple{u.parameters[3:end]...}, sig)
end
function needs_of(D::Decision, v)
    out = B.UnionReading(B.BoundsFault[], B.UnionNeed[], Any[])
    rows = [(r, r.sig) for r in v.record]; append!(rows, [(r, plain_call(r.sig)) for r in v.record if plain_call(r.sig) !== r.sig])
    world, root = Base.get_world_counter(), TW._package_root(v.method.module)
    for (r, sig) in rows
        u = Base.unwrap_unionall(sig)
        u isa DataType && any(B.inside_several, u.parameters) || continue
        ss = B._splits_of(sig)
        for s in (ss isa Vector ? ss : (sig,))
            ms = B.matches(B.lookup(s, 60, world)); ms isa Vector || continue
            for mm in ms
                m = (mm::Core.MethodMatch).method
                B.answered_for(m, root) || continue
                for (n, b) in binds(m, s)
                    any(p -> p.first === n, variables(D, m)) && B.several(b) || continue
                    any(x -> x.method === m && x.var === n && x.at === s, out.needs) && continue
                    file, line = B.row_place(r)
                    push!(out.needs, B.UnionNeed(m, n, s, file, line))
                end
            end
        end
    end
    return out.needs
end
function reading(D::Decision, m::Method, open::Vector{Symbol})
    return get!(D.readings, (m, open)) do
        faults, needs = B.BoundsFault[], B.UnionNeed[]
        for cs in B.check_signatures_of(m; open)
            cs.sig === nothing && (push!(faults, B.BoundsFault(:notyet, B.Msg("not yet: a check signature (", join(cs.unhandled, "; "), ")"), m.module, m.file, Int(m.line))); continue)
            B.TWO[] = true
            r = try B.check_bounds(m.module; ms = Method[m], at = cs, builds = false) finally B.TWO[] = false end
            for v in r.verdicts; append!(faults, v.faults); append!(needs, needs_of(D, v)); end
        end
        B.UnionReading(unique!(faults), needs, Any[])
    end
end
function is_open(D::Decision, m::Method, n::Symbol)
    start!(D, m)
    return !haskey(D.closed[m], n)
end
unmet(D, r) = B.UnionNeed[n for n in r.needs if !(B.passes_alone(D.U, n.method) ? is_open(D, n.method, n.var) : !haskey(start!(D, n.method).closed[n.method], n.var))]
right_at(D, m, open) = (r = reading(D, m, open); isempty(r.faults) && isempty(unmet(D, r)))
"Which variables of the methods, and of the checked methods they call, are one type under the rule. What is thought of a method only shrinks."
function decide(rule::Rule, ms; kw...)
    D = Decision(rule; kw...)
    foreach(m -> start!(D, m), ms)
    rule.need || return D
    again = true
    while again
        again = false; i = 0
        while i < length(D.order)
            m = D.order[i += 1]; open = D.open[m]
            right_at(D, m, open) && continue
            kept = Symbol[]
            length(open) <= 1 || for v in open; right_at(D, m, Symbol[kept; v]) && push!(kept, v); end
            kept == open && continue
            for v in setdiff(open, kept); D.closed[m][v] = :need; end
            D.open[m] = kept; again = true
        end
    end
    return D
end
# S and O: the variables that the author has to annotate
asked(D::Decision, m::Method) = Symbol[n for (n, w) in start!(D, m).closed[m] if w === :need]

# --- does the rule let a call in? ------------------------------------------------------------------------------------------
# the method's variables and what the call's types give each
function binds(m::Method, @nospecialize tt)
    names = Symbol[]; s = m.sig
    while s isa UnionAll; push!(names, s.var.name); s = s.body; end
    env = (ccall(:jl_type_intersection_with_env, Any, (Any, Any), tt, m.sig)::Core.SimpleVector)[2]::Core.SimpleVector
    return [names[i] => env[i] for i in eachindex(names)]
end
one_type(@nospecialize b) = !(b isa Type) || isconcretetype(b) || Base.Compiler.isType(b) || b === Union{}
function parts(@nospecialize(x), out = Any[])        # the types a call's types are made of
    x isa Union ? (parts(x.a, out); parts(x.b, out)) : x isa DataType && (isconcretetype(x) && push!(out, x); foreach(p -> parts(p, out), x.parameters))
    return out
end
function some_one_type(m::Method, n::Symbol, @nospecialize tt)
    vs = TypeVar[]; s = m.sig
    while s isa UnionAll; push!(vs, s.var); s = s.body; end
    i = findfirst(v -> v.name === n, vs)
    for c in parts(tt)
        c <: vs[i].ub || continue
        t = (UnionAll(vs[i], s)){c}
        for v in reverse(vs); v === vs[i] || (t = UnionAll(v, t)); end
        tt <: t && return true
    end
    return false
end
isbox(@nospecialize b) = b isa DataType && b <: Dynamic
box_of(@nospecialize b) = b.parameters[1]
box_in(D, @nospecialize b) = D.rule.boxes === :all || (D.rule.boxes === :selfalone ? self_alone(box_of(b)) : !says_one(D, box_of(b)))
# A family is a member at a union only where the methods that serve the trait there take one. Base's own are plain code, and do.
function member_in(D::Decision, @nospecialize(X), @nospecialize(A), root, depth)
    isbox(A) && return box_in(D, A) ? "" : "a box of $(nameof(box_of(A))) is not in its trait"
    D.rule.members && depth < 4 && A isa DataType && any(B.inside_several, (A,)) || return ""
    es = Any[]; Base.Compiler.operation_entries!(es, Any, X, 0)
    for e in es
        u = Base.unwrap_unionall(e[2])::DataType; ps = u.parameters; mark = e[5]::Int
        D.rule.says !== :nobody && count(i -> mark & (1 << (i - 1)) != 0, 2:length(ps)) > 1 && continue        # (two values of `Self`: none of an open `T`)
        at = Any[ps[1]]
        for i in 2:length(ps); push!(at, mark & (1 << (i - 1)) == 0 ? (ps[i] isa Type && !Base.has_free_typevars(ps[i]) ? ps[i] : Any) : ps[i] isa DataType && ps[i].name === Type.body.name ? Type{A} : A); end
        ms = Base._methods_by_ftype(Tuple{at...}, 20, Base.get_world_counter()); ms isa Vector || continue
        for mm in ms
            m = mm.method
            B.answered_for(m, root) || continue
            ok, why = takes(D, m, Tuple{at...}, root, depth + 1)
            ok || return "its `$(m.name)` takes one type"
        end
    end
    return ""
end
bound_trait(@nospecialize p) = (while p isa TypeVar; p = p.ub; end; istrait(p) ? p : nothing)
function takes(D::Decision, m::Method, @nospecialize(tt), root, depth = 0)
    start!(D, m)
    vars = Dict{Symbol,Any}(); s = m.sig
    while s isa UnionAll; vars[s.var.name] = s.var; s = s.body; end
    for (n, b) in binds(m, tt)
        if b isa TypeVar                     # (`Vector{<:Union{Missing,T}}`: Julia's matching leaves `T` open; is there one type that lets the call in?)
            w = get(D.closed[m], n, nothing)
            w !== nothing && !some_one_type(m, n, tt) && return false, "`$n` is one type ($w), and none takes the call"
            continue
        end
        b isa Type || continue
        w = get(D.closed[m], n, nothing)
        X = bound_trait(vars[n])
        w !== nothing && !one_type(b) && return false, "`$n` is one type ($w)"
        w !== nothing && D.rule.says !== :nobody && X !== nothing && isbox(b) && return false, "`$n` is no box ($w)"
        X !== nothing && one_type(b) && (y = member_in(D, X, b, root, depth); y == "" || return false, y)
        X !== nothing && !one_type(b) && for c in Base.uniontypes(b); y = member_in(D, X, c, root, depth); y == "" || return false, y; end
    end
    for (p, a) in zip((Base.unwrap_unionall(m.sig)::DataType).parameters, (Base.unwrap_unionall(tt)::DataType).parameters)
        X = p isa TypeVar ? nothing : bound_trait(p)
        X === nothing || (y = member_in(D, X, a, root, depth); y == "" || return false, y)
    end
    return true, ""
end
"(the method, \"\"), or (nothing, why): the first method in Julia's order that takes the types and that the rule lets in."
function lets_in(D::Decision, f, types)
    tt = Tuple{Core.Typeof(f), types...}
    ms = Base._methods_by_ftype(tt, -1, Base.get_world_counter()); why = "no method takes these types"
    for mm in ms
        tt <: mm.method.sig || continue
        TW._module_mode(mm.method.module) != 0 || return mm.method, ""          # plain code: no rule reads it
        ok, w = takes(D, mm.method, tt, TW._package_root(mm.method.module))
        ok && return mm.method, ""
        why = w
    end
    return nothing, why
end
"B': the faults of a call read at its own types, and of each call in it that binds a variable of a checked method to several types."
function line_faults(m::Method, @nospecialize(tt), seen = Any[])
    any(x -> x === tt, seen) && return B.BoundsFault[]
    push!(seen, tt); D = Decision(RULES[:B])
    r = B.check_bounds(m.module; ms = Method[m], at = TW.CheckSignature(m, tt, TW.StandInVar[], String[]), builds = false)
    out = B.BoundsFault[]
    for v in r.verdicts
        append!(out, v.faults)
        for n in needs_of(D, v); Base.isdispatchtuple(n.at) && append!(out, line_faults(n.method, n.at, seen)); end
    end
    return out
end
line_passes(m, tt) = isempty(line_faults(m, tt))
end
