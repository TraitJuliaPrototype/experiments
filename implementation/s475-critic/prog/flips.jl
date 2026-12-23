# E-905: how often would the rule change which method runs, were an abstract type in a union made a trait?
#     julia flips.jl <trait|model> <out file> [package...]
# Over every method loaded: a method with, at an argument, a union of an abstract type A and a closed type that is not
# under A. A is replaced by a trait in that method and in each method of the function that meets it, and the two orders
# are compared: plain Julia's of the signatures as written, and the rule's of the signatures with the trait.
#   trait: A becomes a fresh open set with A's parameters (on the stage's build; the order is Julia's own answer).
#   model: A becomes `Any`, and two signatures that become equal keep the order as written. This is the rule read as
#          "every closed type counts as a member of every trait"; it runs on plain Julia. `trait` and `model` are
#          compared on the stage's build to see what the model is worth.
# A count sizes the matter: it says what authors wrote with abstract types, not what a port would write.
const MODE = ARGS[1]; const OUT = ARGS[2]
for p in ARGS[3:end]; Core.eval(Main, :(using $(Symbol(p)))); end
const SETS = isdefined(Core, :All)
isset(@nospecialize(t)) = SETS && (u = Base.unwrap_unionall(t); u isa DataType && ccall(:jl_is_open_set, Cint, (Any,), u) != 0)
hasset(@nospecialize(t)) = SETS && ccall(:jl_has_open_set, Cint, (Any,), t) != 0
const W = Base.get_world_counter()
const TYPENAME = Base.unwrap_unionall(Type).name; const ALLNAME = SETS ? Base.unwrap_unionall(Core.All).name : TYPENAME

# --- the parts of a union at the top of an argument's type; a variable stands for its bound
function arms(@nospecialize(p))
    p = Base.unwrap_unionall(p)
    p isa TypeVar && return arms(p.ub)
    p isa Core.TypeofVararg && return isdefined(p, :T) ? arms(p.T) : Any[Any]
    p isa Union && return vcat(arms(p.a), arms(p.b))
    Any[p]
end
isabs(@nospecialize(a)) = a isa DataType && a !== Any && isabstracttype(a) && a.name !== TYPENAME && !isset(a)
wrapper(@nospecialize(a)) = a.name.wrapper
under(@nospecialize(c), @nospecialize(a)) = c isa DataType && c.name.wrapper <: a.name.wrapper
hassuper(@nospecialize(c)) = c isa DataType && c !== Any && supertype(c.name.wrapper) !== Any     # a closed supertype other than Any exists

# --- a type with every application of the type named `name` replaced by X (a wrapper with the same parameters, or Any)
struct Unbuilt <: Exception end
function subst(@nospecialize(t), name::Core.TypeName, @nospecialize(X), env::IdDict{Any,Any})
    if t isa TypeVar
        return get(env, t, t)
    elseif t isa Union
        return Union{subst(t.a, name, X, env), subst(t.b, name, X, env)}
    elseif t isa UnionAll
        v = t.var; lb = subst(v.lb, name, X, env); ub = subst(v.ub, name, X, env)
        v2 = (lb === v.lb && ub === v.ub) ? v : TypeVar(v.name, lb, ub)
        env[v] = v2
        body = subst(t.body, name, X, env)
        delete!(env, v)
        return ccall(:jl_has_typevar, Cint, (Any, Any), body, v2) != 0 ? UnionAll(v2, body) : body
    elseif t isa Core.TypeofVararg
        isdefined(t, :T) || return t
        T = subst(t.T, name, X, env)
        return isdefined(t, :N) ? Vararg{T, subst(t.N, name, X, env)} : Vararg{T}
    elseif t isa DataType
        ps = Any[subst(p, name, X, env) for p in t.parameters]
        t.name === name && return X === Any ? Any : (isempty(ps) ? X : X{ps...})
        (isempty(ps) || all(i -> ps[i] === t.parameters[i], eachindex(ps))) && return t
        t.name === Tuple.name && return Tuple{ps...}
        return t.name.wrapper{ps...}
    end
    t
end
sub(@nospecialize(t), name, @nospecialize(X)) = try subst(t, name, X, IdDict{Any,Any}()) catch; nothing end

const TRAITS = IdDict{Any,Any}()
function trait_for(name::Core.TypeName)
    MODE == "model" && return Any
    get!(TRAITS, name) do
        n = length(Base.unwrap_unionall(name.wrapper).parameters)
        tvs = Any[TypeVar(Symbol(:P, i)) for i in 1:n]
        t = Core._abstracttype(Main, Symbol("X", length(TRAITS) + 1, "_", name.name), Core.svec(tvs...))
        ccall(:jl_set_open_set, Cvoid, (Any,), t)
        Core._setsuper!(t, Any); Core._typebody!(false, t)
        t
    end
end

ord(@nospecialize(a), @nospecialize(b)) = Base.morespecific(a, b) ? 1 : Base.morespecific(b, a) ? 2 : 0
# the rule's order of the two signatures with A as a trait
function ruled(@nospecialize(a), @nospecialize(b), name, plain::Int)
    X = trait_for(name); a2 = sub(a, name, X); b2 = sub(b, name, X)
    (a2 === nothing || b2 === nothing) && return -1
    r = try ord(a2, b2) catch; return -1 end
    MODE == "model" && r == 0 && a2 == b2 && return plain       # of two that rank the same, the narrower as written
    r
end

# the method's signature with argument i at the closed parts of its union alone
function narrowed(m::Method, i::Int, closed)
    u = Base.unwrap_unionall(m.sig); ps = Any[u.parameters...]
    p = ps[i]; c = Union{closed...}
    ps[i] = p isa Core.TypeofVararg ? (isdefined(p, :N) ? Vararg{c, p.N} : Vararg{c}) : c
    try Base.rewrap_unionall(Tuple{ps...}, m.sig) catch; nothing end
end
first_match(@nospecialize(T)) = try (ms = Base._methods_by_ftype(T, -1, W); (ms isa Vector && !isempty(ms)) ? ms[1].method : nothing) catch; nothing end

const byf = IdDict{Any,Vector{Method}}()
let n = 0
    for m in Base.MethodList(Core.methodtable)
        push!(get!(byf, Base.unwrap_unionall(m.sig).parameters[1], Method[]), m); n += 1
    end
    println("# flips $(MODE) | methods $n, functions $(length(byf)), packages: $(join(ARGS[3:end], " "))")
end
ownmod(m::Module) = (r = Base.moduleroot(m); r === Base || r === Core || Base.in_sysimage(Base.PkgId(r)) || startswith(string(pathof(r)), Sys.STDLIB)) ? "Base and stdlibs" : string(r)
owner(name::Core.TypeName) = try ownmod(name.module) catch; "?" end
show_sig(m::Method) = string(m.module, ".", m.name, " ", replace(string(Tuple{Base.unwrap_unionall(m.sig).parameters[2:end]...}), r"#+\d+" => "#"), " ", basename(string(m.file)), ":", m.line)

const KIND = Dict((1, 2) => "flip", (1, 0) => "unordered", (0, 2) => "decided-other", (0, 1) => "decided-union", (2, 1) => "reverse", (2, 0) => "unordered-other")
lines = String[]; tally = Dict{Tuple{String,String},Int}(); seen = 0; cand_methods = 0; cand_super = 0; skipped = 0; pairs = 0
cands_by_owner = Dict{String,Int}()
for (f, ms) in byf, m in ms
    u = Base.unwrap_unionall(m.sig); done = Set{Any}(); iscand = false
    for i in 2:length(u.parameters)
        as = arms(u.parameters[i]); length(as) < 2 && continue
        any(a -> a === Any, as) && continue
        for A in as
            isabs(A) || continue
            closed = Any[c for c in as if c !== A && !isset(c) && !under(c, A) && !hasset(c)]
            isempty(closed) && continue
            (A.name, i) in done && continue; push!(done, (A.name, i))
            iscand || (global cand_methods += 1; iscand = true; cands_by_owner[owner(A.name)] = get(cands_by_owner, owner(A.name), 0) + 1;
                       any(hassuper, closed) && (global cand_super += 1))
            T = narrowed(m, i, closed)
            for m2 in ms
                m2 === m && continue
                typeintersect(m.sig, m2.sig) === Union{} && continue
                global pairs += 1
                p = ord(m.sig, m2.sig); r = ruled(m.sig, m2.sig, A.name, p)
                r == -1 && (global skipped += 1; continue)
                p == r && continue
                k = get(KIND, (p, r), "other")
                # do the two meet at the union's closed parts, and does plain Julia call the union's method there?
                at = T === nothing ? Union{} : typeintersect(T, m2.sig)
                where_ = at === Union{} ? "not at the closed part" : first_match(at) === m ? "plain Julia calls the union's method there" : "another method comes first there"
                tally[(k, where_)] = get(tally, (k, where_), 0) + 1
                tally[(k * " | A of " * owner(A.name), where_)] = get(tally, (k * " | A of " * owner(A.name), where_), 0) + 1
                push!(lines, "$k | $where_ | $(A.name.wrapper) | $(show_sig(m)) | $(show_sig(m2))")
            end
        end
    end
end
open(io -> foreach(l -> println(io, l), sort!(lines)), OUT, "w")
println("methods with a union of an abstract type and a closed type not under it, at an argument: $cand_methods; of them with a closed part that has a closed supertype: $cand_super")
println("    by the owner of the abstract type: ", join(["$k $v" for (k, v) in sort!(collect(cands_by_owner); by = last, rev = true)], "; "))
println("pairs with a method of the same function that meets it: $pairs; not rebuilt with the trait: $skipped; order changed: $(length(lines))")
for (k, v) in sort!(collect(tally); by = x -> (x[1][1], x[1][2])); println("    ", rpad(k[1], 44), " ", rpad(k[2], 46), " ", v); end

# --- trait code as written: an argument typed by a union of a trait and a closed type. Its part is *hidden* where
# another method comes before the union's method, meets the closed part, and would not come before a method written at
# the closed part alone; and the table calls that other method there. This is the condition of the report the review
# proposes (finding 550); the count is what the report would print for the code loaded.
if SETS
    hidden = String[]; mixed = 0; mixedpairs = 0
    for (f, ms) in byf, m in ms
        hasset(m.sig) || continue
        u = Base.unwrap_unionall(m.sig)
        for i in 2:length(u.parameters)
            as = arms(u.parameters[i]); length(as) < 2 && continue
            any(a -> a === Any, as) && continue
            setpart(a) = isset(a) || (a isa DataType && a.name === ALLNAME)     # a part that is a trait, or an intersection
            any(setpart, as) || continue
            closed = Any[c for c in as if !setpart(c)]
            isempty(closed) && continue
            global mixed += 1
            T = narrowed(m, i, closed); T === nothing && continue
            for m2 in ms
                m2 === m && continue
                at = typeintersect(T, m2.sig); at === Union{} && continue
                global mixedpairs += 1
                Base.morespecific(m2.sig, m.sig) || continue                 # the other method comes before the union's
                (Base.morespecific(m2.sig, T) || (T <: m2.sig && m2.sig <: T)) && continue   # and before its closed part too: nothing hidden
                fm = first_match(at)
                push!(hidden, (fm === m2 ? "hidden" : "covered by a third method") * " | $(show_sig(m)) | $(show_sig(m2))")
            end
        end
    end
    println("as written: arguments typed by a union of a trait and a closed type $mixed; pairs with a method that meets the closed part $mixedpairs; hidden parts $(count(startswith("hidden"), hidden)); covered by a third method $(count(startswith("covered"), hidden))")
    foreach(l -> println("    ", l), first(sort!(hidden), 20))
end
