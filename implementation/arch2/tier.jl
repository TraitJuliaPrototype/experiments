# The surface of Base completed (rules 21, 22, 23): what the pieces need and `TraitBase` lacks, shared by the pieces.
# - A row is `(id, piece that asked first, declaration)`. "In place": entered on Base's own function by the library's own `@declare`, in the
#   module that owns the function, as `base/declared.jl` enters Base's.
# - TIER=off: nothing is declared (today's surface). TIER=wide: beside each function's rows its companion `f(xs...)::Any` (see `WIDE`).
using TraitWorld
# - DROP=<i>: row i is not declared (`ROWS` numbers them, constructors after the rest); KEEP=<i,j,…>: only these are.
const TIER = get(ENV, "TIER", "on")
dropped(i) = haskey(ENV, "DROP") ? string(i) == ENV["DROP"] : haskey(ENV, "KEEP") ? !(string(i) in split(ENV["KEEP"], ',')) : false
const DECLS = Tuple{Symbol,Symbol,Module,Expr}[]           # (piece, function, its owner, the declaration)
macro inplace(piece, mod, ex)
    c = ex; while c isa Expr && c.head in (:where, :(::)); c = c.args[1]; end
    subst(e) = e === :Callable ? TraitWorld.Callable : e isa Expr ? Expr(e.head, map(subst, e.args)...) : e      # (`Base.Callable` is another thing)
    ex = subst(ex)
    return :(push!(DECLS, ($(QuoteNode(piece)), $(QuoteNode(c.args[1])), $(esc(mod)), $(QuoteNode(ex)))); nothing)
end

# --- containers: vectors
@inplace containers Base getindex(v::Vector{T}, i::Int)::T where {T}
@inplace containers Base getindex(v::Vector{T}, r::UnitRange{Int})::Vector{T} where {T}
@inplace containers Base getindex(t::Type{T})::Vector{T} where {T}
@inplace containers Base setindex!(v::Vector{T}, x::T, i::Int)::Vector{T} where {T}
@inplace containers Base pop!(v::Vector{T})::T where {T}
@inplace containers Base copy(v::Vector{T})::Vector{T} where {T}
@inplace containers Base sort!(v::Vector{T}; lt::Callable{Tuple{T, T}, Bool})::Vector{T} where {T}
@inplace containers Base sort(v::Vector{T}; lt::Callable{Tuple{T, T}, Bool})::Vector{T} where {T}
@inplace containers Base iterate(v::Vector{T})::Union{Nothing, Tuple{T, Int}} where {T}
@inplace containers Base iterate(v::Vector{T}, i::Int)::Union{Nothing, Tuple{T, Int}} where {T}
# --- containers: dictionaries
@inplace containers Base copy(d::Dict{K, V})::Dict{K, V} where {K, V}
@inplace containers Base pop!(d::Dict{K, V}, k::K)::V where {K, V}
@inplace containers Base delete!(d::Dict{K, V}, k::K)::Dict{K, V} where {K, V}
@inplace containers Base iterate(d::Dict{K, V})::Union{Nothing, Tuple{Pair{K, V}, Int}} where {K, V}
@inplace containers Base iterate(d::Dict{K, V}, s::Int)::Union{Nothing, Tuple{Pair{K, V}, Int}} where {K, V}
@inplace containers Base collect(d::Dict{K, V})::Vector{Pair{K, V}} where {K, V}
@inplace containers Base last(p::Pair{A, B})::B where {A, B}
# (a method of a package's own dictionary: its type is no `Dict`)
@inplace containers Base get(d::AbstractDict{K, V}, k::K, default::D)::Union{V, D} where {K, V, D}
@inplace containers Base copy(d::AbstractDict{K, V})::AbstractDict{K, V} where {K, V}
# (not entered: the entry did not return in minutes, logs/rowtime-a.log)  @inplace containers Base iterate(d::AbstractDict{K, V})::Union{Nothing, Tuple{Pair{K, V}, Any}} where {K, V}
# (not entered: the entry did not return in minutes, logs/rowtime-a.log)  @inplace containers Base iterate(d::AbstractDict{K, V}, s)::Union{Nothing, Tuple{Pair{K, V}, Any}} where {K, V}
@inplace containers Base merge!(d::D, other::AbstractDict)::D where {D <: AbstractDict}
@inplace containers Base getindex(d::AbstractDict{K, V}, k::K)::V where {K, V}
@inplace containers Base setindex!(d::D, v::V, k::K)::D where {K, V, D <: AbstractDict{K, V}}
# --- containers: what a package's own collection adds methods to (rule 10)
@inplace containers Base push!(c::C, x::Any)::C where {C}
@inplace containers Base pop!(c::Any)::Any
@inplace containers Base union!(a::C, b::Any)::C where {C}
@inplace containers Base intersect!(a::C, b::Any)::C where {C}
@inplace containers Base issubset(a::Any, b::Any)::Bool
@inplace containers Base setdiff(a::Any, b::Any)::Any
# --- containers: numbers, ranges, text
@inplace containers Base (>)(a::Any, b::Any)::Base.BoolLike
@inplace containers Base (>=)(a::Any, b::Any)::Base.BoolLike
@inplace containers Base div(a::T, b::T)::T where {T <: Integer}
@inplace containers Base (:)(a::T, b::T)::UnitRange{T} where {T <: Integer}
@inplace containers Base (:)(a::T, s::T, b::T)::StepRange{T, T} where {T <: Integer}
@inplace containers Base isempty(x::Any)::Bool
@inplace containers Base string(xs::Any...)::String
# --- toml: text
@inplace toml Base isvalid(c::AbstractChar)::Bool
@inplace toml Base.Unicode iscntrl(c::AbstractChar)::Bool
@inplace toml Base contains(a::AbstractString, b::Any)::Bool
@inplace toml Base ndigits(x::Integer; base::Integer, pad::Integer)::Int
# (`error(xs::Any...)::Union{}`: holds, and Julia's inference raised an internal error in plain code that calls it, rounds 2 and 3)
# --- toml: numbers, collections, destructuring
@inplace toml Base (!=)(a::Any, b::Any)::Base.BoolLike
@inplace toml Base isinf(x::Real)::Bool
@inplace toml Base (in)(x::Any, s::AbstractSet)::Bool
@inplace toml Base values(d::Dict{K, V})::Base.ValueIterator{Dict{K, V}} where {K, V}
@inplace toml Base vect(x::T)::Vector{T} where {T}
# (destructuring: `indexed_iterate(x, i)`'s result depends on the value of `i`; a row `::Tuple{Any, Any}` holds and loses the element's type, round 2)
# --- stats: ranges, reductions, sorting
# (`step(r::AbstractRange{T})::T` does not hold: `step(StepRange(0x01, 1, 0x05))` is an `Int`. `map(f, v)::Vector{T}` does not: `map` narrows the element type.
#  `collect(itr::Iterable{T})::Vector{T}` does not: a matrix is a member)
@inplace stats Base first(r::AbstractRange{T})::T where {T}
@inplace stats Base last(r::AbstractRange{T})::T where {T}
@inplace stats Base length(r::AbstractRange)::IntegerLike
@inplace stats Base sum(f::Callable{Tuple{T}, F}, v::Vector{T})::F where {T, F <: FloatLike}
@inplace stats Base sum(v::Vector{F})::F where {F <: FloatLike}
@inplace stats Base minimum(v::Vector{T})::T where {T <: Comparable}
@inplace stats Base maximum(v::Vector{T})::T where {T <: Comparable}
@inplace stats Base findfirst(f::Callable{Tuple{T}, Bool}, v::Vector{T})::Union{Nothing, Int} where {T}
@inplace stats Base.Sort partialsort!(v::Vector{T}, k::Int)::T where {T <: Base.Comparable}
@inplace stats Base (+)(a::T, b::T, c::T)::T where {T <: Additive}
@inplace stats Base (*)(a::T, b::T, c::T)::T where {T <: Arithmetic}
@inplace stats Base isodd(n::Integer)::Bool
@inplace stats Base isnothing(x::Any)::Bool
# a constructor's row is entered on the type (`Type{Dict{K, V}}`); `@declare` has no form for one, Julia's own entry point takes it
const CTORS = Tuple{Symbol,Any,Any,Any}[]                  # (piece, the type, the call's tuple type with the variables, the result)
push!(CTORS, (:containers, Dict, Tuple{Type{Dict{K, V}}} where {K, V}, Dict{K, V} where {K, V}))
push!(CTORS, (:containers, NamedTuple, Tuple{Type{NamedTuple{N}}, T} where {N, T <: Tuple}, NamedTuple{N, T} where {N, T <: Tuple}))     # a keyword call builds one
push!(CTORS, (:toml, String, Tuple{Type{String}, AbstractString}, String))

# `@declare` on Base's function in a session enters the row and then checks every method the function has against it, which takes minutes for the wide
# functions (logs/rowtime-*.log). Here the row is entered as `base/declared.jl` enters Base's, unchecked; `sound.jl` checks the methods. The same steps
# otherwise: the owner, the result's variables, the nesting with the other rows.
function enter!(mod, f, sig, rt, kw, vars, file, line)
    TW = TraitWorld; F = typeof(f); fm = F.name.module
    fm === mod || throw(ArgumentError("$f is $fm's"))
    free = TW._free_vars(sig)
    for v in reverse(vars); any(w -> w === v, free) && (sig = UnionAll(v, sig)); end
    all(v -> any(w -> w === v, free), TW._free_vars(rt)) || throw(ArgumentError("a variable of the result occurs in no argument"))
    TW._check_nesting(f, sig, rt, kw)
    ccall(:jl_declare_signature, Cvoid, (Any, Any), f, Core.svec(sig, rt, kw, mod, file, line)); TW._note_declared!(f)
    return nothing
end
swap(x) = x isa GlobalRef && x.name === :_declare_signature! ? enter! : x isa Symbol && x === :_declare_signature! ? enter! :
    x isa Expr ? (x.head === :. && x.args[end] == QuoteNode(:_declare_signature!) ? enter! : Expr(x.head, map(swap, x.args)...)) : x
declare_expr(M, ex) = swap(macroexpand(M, Expr(:macrocall, GlobalRef(TraitWorld, Symbol("@declare")), LineNumberNode(1, :tier), ex)))
function enter_ctor!((p, X, sig, rt))
    vars = TypeVar[]; s = sig; while s isa UnionAll; push!(vars, s.var); s = s.body; end
    r = rt; for v in vars; r = r{v}; end
    ccall(:jl_declare_signature, Cvoid, (Any, Any), Base.unwrap_unionall(sig).parameters[1].parameters[1], Core.svec(sig, r, nothing, Base, :tier, 1))
    return nothing
end
if TIER != "off"
    for (i, (p, f, M, ex)) in enumerate(DECLS)
        dropped(i) && continue
        try Core.eval(M, declare_expr(M, ex))
        catch e; println("DECLERROR\t", ex, "\t", first(replace(sprint(showerror, e), r"\s+" => " "), 500)); end
    end
    for (i, c) in enumerate(CTORS)
        dropped(length(DECLS) + i) && continue
        try enter_ctor!(c)
        catch e; println("DECLERROR\t", c[3], "\t", first(sprint(showerror, e), 500)); end
    end
    if TIER == "wide"
        for (f, M) in unique((f, M) for (_, f, M, _) in DECLS)
            try Core.eval(M, Expr(:macrocall, GlobalRef(TraitWorld, Symbol("@declare")), LineNumberNode(1, :tier), :($f(xs...)::Any)))
            catch e; println("DECLERROR\twide $f\t", first(replace(sprint(showerror, e), r"\s+" => " "), 500)); end
        end
    end
end

"The completed surface: `TraitBase`'s names and the tier's."
module Tier
using TraitWorld
for n in names(TraitWorld.TraitBase)
    n === :TraitBase && continue
    Core.eval(Tier, Expr(:import, Expr(:(:), Expr(:., :TraitWorld, :TraitBase), Expr(:., n)))); Core.eval(Tier, Expr(:export, n))
end
for (_, f, _, _) in Main.DECLS
    isdefined(Tier, f) && Base.isexported(Tier, f) && continue
    isdefined(TraitWorld.TraitBase, f) || Core.eval(Tier, Expr(:import, Expr(:(:), Expr(:., :Base), Expr(:., f)))); Core.eval(Tier, Expr(:export, f))
end
export Dict
end
