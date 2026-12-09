# A static estimate of what rule (c) of open issue 273 meets in the ports: method definitions parsed from source
# (no package is loaded). Heuristic: names are classified by spelling, not by evaluation.
#   julia audit_static.jl <label>=<dir> ...
const BASE_TRAITS = Set([:HasLength, :Iterable, :Indexable, :MutableIndexable, :Resizable, :Keyed, :HasProperty,
                         :Solvable, :LinearOp, :BoundedText, :Callable, :All, :Dynamic, :Compiled])
const BASE_ABSTRACT = Set([:Any, :AbstractVector, :AbstractArray, :AbstractMatrix, :AbstractVecOrMat, :AbstractString,
    :AbstractDict, :AbstractSet, :AbstractFloat, :AbstractRange, :AbstractUnitRange, :Number, :Real, :Integer, :Signed,
    :Unsigned, :Function, :IO, :Type, :DataType, :Tuple, :NamedTuple, :AbstractChar, :Exception, :Base, :Vararg,
    :AbstractIrrational, :Rational, :Complex, :Ref, :Array, :Vector, :Matrix, :Dict, :Set, :Pair, :SubArray,
    :UnionAll, :Union, :Module, :Enum, :AbstractChannel, :AbstractDisplay, :AbstractPattern, :AbstractMatch])
# of these, the parametric concrete families (Vector, Dict, …) are abstract only when written without parameters

struct Def
    file::String; line::Int; fname::Any; foreign::Bool
    args::Vector{Any}; wherevars::Vector{Any}; kw::Bool
end

headname(x) = x isa Symbol ? x : x isa Expr && x.head === :curly ? headname(x.args[1]) :
              x isa Expr && x.head === :. ? (x.args[end] isa QuoteNode ? x.args[end].value : nothing) :
              x isa Expr && x.head === :where ? headname(x.args[1]) : nothing

const ABSTRACTS = Set{Symbol}()
const ALLTRAITS = Set{Symbol}()
function collect!(defs, traits, exports, ex, file, line, depth = 0)
    ex isa Expr || return line
    if ex.head === :abstract
        t = ex.args[1]; t isa Expr && t.head === :<: && (t = t.args[1])
        h = headname(t); h isa Symbol && push!(ABSTRACTS, h)
        return line
    end
    if ex.head === :macrocall
        name = ex.args[1]
        ns = name isa Symbol ? name : name isa Expr && name.head === :. ? name.args[end].value : nothing
        if ns === Symbol("@trait")
            for a in ex.args[3:end]
                a isa LineNumberNode && continue
                t = a isa Expr && a.head === :<: ? a.args[1] : a
                h = headname(t); h isa Symbol && (push!(traits, h); push!(ALLTRAITS, h)); break
            end
            return line
        end
        for a in ex.args[2:end]; a isa LineNumberNode && (line = a.line; continue); collect!(defs, traits, exports, a, file, line, depth); end
        return line
    end
    if ex.head === :export || ex.head === :public
        for a in ex.args; a isa Symbol && push!(exports, a); end
        return line
    end
    if ex.head === :function || (ex.head === :(=) && ex.args[1] isa Expr && is_sig(ex.args[1]))
        d = parse_sig(ex.args[1], file, line)
        d === nothing || push!(defs, d)
        return line              # no nested definitions
    end
    if ex.head in (:module, :block, :toplevel, :if, :elseif, :let, :for, :const, :global, :local) || ex.head === :(=)
        for a in ex.args
            a isa LineNumberNode && (line = a.line; continue)
            collect!(defs, traits, exports, a, file, line, depth + 1)
        end
    end
    return line
end
function is_sig(s)
    while s isa Expr && (s.head === :where || s.head === :(::)); s = s.args[1]; end
    return s isa Expr && s.head === :call
end
function parse_sig(s, file, line)
    wv = Any[]
    while s isa Expr && (s.head === :where || s.head === :(::))
        s.head === :where && append!(wv, s.args[2:end])
        s = s.args[1]
    end
    (s isa Expr && s.head === :call) || return nothing
    f = s.args[1]
    f isa Expr && f.head === :(::) && return Def(file, line, :callable_object, false, Any[], wv, false)  # (x::T)(…)
    foreign = f isa Expr && f.head === :.
    args = Any[]; kw = false
    for a in s.args[2:end]
        a isa Expr && a.head === :parameters && (kw = true; continue)
        a isa Expr && a.head === :kw && (a = a.args[1])
        a isa Expr && a.head === :macrocall && (a = a.args[end])           # @nospecialize(x::T)
        a isa Expr && a.head === :... && (a = a.args[1])
        push!(args, a isa Expr && a.head === :(::) ? a.args[end] : :Any)
    end
    return Def(file, line, f, foreign, args, wv, kw)
end

# classify one where variable: its name, and whether its upper bound is a trait
function wherevar(v, traits)
    v isa Symbol && return (v, false)
    if v isa Expr && v.head === :<:
        n = v.args[1]; h = headname(v.args[2])
        return (n, h isa Symbol && (h in traits || h in BASE_TRAITS || h in ALLTRAITS))
    end
    v isa Expr && v.head === :comparison && return (v.args[3], false)
    v isa Expr && v.head === :>: && return (v.args[1], false)
    return (nothing, false)
end
mentions(x, n) = x === n || (x isa Expr && any(a -> mentions(a, n), x.args))

function classify(d::Def, traits)
    vars = [wherevar(v, traits) for v in d.wherevars]
    istrait(h) = h isa Symbol && (h in traits || h in BASE_TRAITS || h in ALLTRAITS)
    untyped = 0; abstract_base = 0; valuevar = 0; settyped = 0
    for a in d.args
        h = headname(a)
        if a === :Any
            untyped += 1
        elseif a isa Symbol && any(v -> v[1] === a, vars)
            # the argument's own type is a where variable
            b = vars[findfirst(v -> v[1] === a, vars)]
            b[2] ? (settyped += 1) : (valuevar += 1)
        elseif istrait(h)
            settyped += 1
        elseif h isa Symbol && h in ABSTRACTS
            abstract_base += 1
        elseif h isa Symbol && h in BASE_ABSTRACT && (a isa Symbol || h in (:AbstractVector, :AbstractArray, :AbstractMatrix,
                 :AbstractVecOrMat, :AbstractString, :AbstractDict, :AbstractSet, :Type, :Tuple, :NamedTuple, :Function, :Union) &&
                 (h !== :Union))
            abstract_base += 1
        end
    end
    # a where variable no set bounds that only parametrizes arguments (an associated type left free, an element type)
    paramvar = count(v -> v[1] !== nothing && !v[2] && !any(a -> a === v[1], d.args) && any(a -> mentions(a, v[1]), d.args), vars)
    return (; untyped, abstract_base, valuevar, settyped, paramvar)
end

function audit(label, dir)
    defs = Def[]; traits = Set{Symbol}(); exports = Set{Symbol}()
    files = String[]
    for (root, _, fs) in walkdir(dir), f in fs
        endswith(f, ".jl") && push!(files, joinpath(root, f))
    end
    for f in sort(files)
        ex = try Meta.parseall(read(f, String); filename = f) catch; continue end
        collect!(defs, traits, exports, ex, f, 0)
    end
    surface(d) = d.foreign || (d.fname isa Symbol && d.fname in exports)
    function tally(ds)
        n = length(ds); u = a = v = p = s = clean = anyfree = 0
        for d in ds
            c = classify(d, traits)
            c.untyped > 0 && (u += 1); c.abstract_base > 0 && (a += 1); c.valuevar > 0 && (v += 1)
            c.paramvar > 0 && (p += 1); c.settyped > 0 && (s += 1)
            free = c.untyped > 0 || c.abstract_base > 0 || c.valuevar > 0 || c.paramvar > 0
            free && (anyfree += 1)
        end
        return (; n, untyped = u, abstract_base = a, valuevar = v, paramvar = p, settyped = s, anyfree)
    end
    all = tally(defs); surf = tally(filter(surface, defs)); forn = tally(filter(d -> d.foreign, defs))
    println(rpad(label, 22), " | files ", lpad(length(files), 3), " | traits ", lpad(length(traits), 3), " | exported or public names ", lpad(length(exports), 4))
    for (nm, t) in (("all methods", all), ("surface (exported, public, or another module's function)", surf), ("  of them another module's function", forn))
        println("    ", rpad(nm, 58), " n=", lpad(t.n, 5), " | an untyped arg ", lpad(t.untyped, 5), " | an arg at an abstract type that is no trait ", lpad(t.abstract_base, 5),
                " | an arg typed by a free variable ", lpad(t.valuevar, 4), " | a free variable in a parameter ", lpad(t.paramvar, 4),
                " | an arg at a trait ", lpad(t.settyped, 5), " | any of the four free kinds ", lpad(t.anyfree, 5), " (", n_pct(t.anyfree, t.n), ")")
    end
end
n_pct(a, n) = n == 0 ? "-" : string(round(100a / n; digits = 1), " %")

for a in ARGS            # first pass: every directory's traits and abstract types
    _, dir = split(a, "="; limit = 2)
    for (root, _, fs) in walkdir(dir), f in fs
        endswith(f, ".jl") || continue
        ex = try Meta.parseall(read(joinpath(root, f), String)) catch; continue end
        collect!(Def[], Set{Symbol}(), Set{Symbol}(), ex, f, 0)
    end
end
println("traits in all directories: ", length(ALLTRAITS), "; abstract types declared: ", length(ABSTRACTS))
for a in ARGS
    label, dir = split(a, "="; limit = 2)
    audit(label, dir)
end
