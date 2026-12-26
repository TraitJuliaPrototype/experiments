# (widen.jl's input: what this stage adds to Base's comparisons, as definitions in a session of the julia before it)
# This file is a part of Julia. License is MIT: https://julialang.org/license

# `Option{T}`: a value that may be missing, as a type of its own (E-1013; the design: experiments/implementation/opt).
# `Union{Missing, T}` is a set of two types: no value has it as its type, so a method written over `Vector{T}` is not
# told that the cells may be missing. `Vector{Option{T}}` has cells of one type. Plain code keeps its unions; nothing
# here has a method for them. Loaded after `declared.jl`: its declared rows stand beside the type.

"""
    Option{T}

A value of type `T` that may be missing. The cells of a table's column with gaps are of this type.

    x = Option{Float64}(1.5)        # a value that is there
    m = Option{Float64}(missing)    # none
    x == 1.5                        # true
    m != 1.5                        # true: a missing value differs from every value that is there
    x > 1                           # an Option{Bool}: missing where `x` is
    x[]                             # 1.5; an error for `m`
    ismissing(m)                    # true
    coalesce(m, 0.0)                # 0.0: the value, or this where there is none

- **Into an `Option`:** `convert`, so a plain value or `missing` can be stored: `v[i] = 2.0`, `v[i] = missing`,
  `convert(Vector{Option{Float64}}, [0.5, missing])`.
- **Out of it:** `x[]`, `coalesce(x, d)`, `skipmissing(v)`; `coalesce.(v, missing)` is the column as plain code writes
  it, a `Vector{Union{Missing, T}}`.
- **Equality** is a `Bool`: two missing values are equal, and `!=` is the negation.
- **The order** (`<`, `<=`, `>`, `>=`) gives an `Option{Bool}`, so a condition says what a missing one counts as:
  `coalesce(x > 1, false)`. Sorting puts missing values last.
- **No arithmetic, no `min` or `max`:** `map(f, x)` applies `f` to the value where there is one.

`T` is the type of a value that is there, so it may not hold `missing` itself.
"""
struct Option{T}
    held::Union{Missing,T}      # not for users: `x[]`, `coalesce` and `ismissing` read it
    global _some(::Type{T}, x::T) where {T} = Missing <: T ? _no_option(T) : new{T}(x)
    global _none(::Type{T}) where {T} = Missing <: T ? _no_option(T) : new{T}(missing)
end
public Option

@noinline _no_option(@nospecialize T) =
    throw(ArgumentError(LazyString("Option{", T, "}: `T` is the type of a value that is there, so it may not hold `missing` itself")))
@noinline _nothing_there(@nospecialize T) =
    throw(MissingException(LazyString("the value is missing (an empty Option{", T, "}). Ask `ismissing(x)` before `x[]`, or say what a missing one counts as: `coalesce(x, d)`")))

Option{T}(x::T) where {T} = _some(T, x)
Option{T}(::Missing) where {T} = _none(T)
Option{T}(x::Option{T}) where {T} = x
Option{T}(x::Option) where {T} = (v = x.held; v === missing ? _none(T) : _some(T, convert(T, v)::T))
Option{T}(x) where {T} = _some(T, convert(T, x)::T)
Option(x::T) where {T} = _some(T, x)
convert(::Type{Option{T}}, x::Option{T}) where {T} = x
convert(::Type{Option{T}}, x) where {T} = Option{T}(x)

getindex(x::Option{T}) where {T} = (v = x.held; v === missing ? _nothing_there(T) : v)
ismissing(x::Option) = x.held === missing
coalesce(x::Option{T}, d::T) where {T} = (v = x.held; v === missing ? d : v)
coalesce(x::Option{T}, d::Option{T}) where {T} = x.held === missing ? d : x
coalesce(x::Option, ::Missing) = x.held
coalesce(x::Option{T}, d) where {T} = (v = x.held; v === missing ? convert(T, d)::T : v)
coalesce(x::Option, d, e, rest...) = coalesce(coalesce(x, d), e, rest...)
map(f, x::Option{T}) where {T} = (S = promote_op(f, T); v = x.held; v === missing ? _none(S) : _some(S, f(v)))

# Equality: a `Bool`. A plain value, and `missing`, compare as the `Option` they would make.
==(a::Option, b::Option) = (x = a.held; y = b.held; x === missing ? y === missing : y !== missing && x == y)::Bool
==(a::Option, ::Missing) = a.held === missing
==(::Missing, b::Option) = b.held === missing
isequal(a::Option, b::Option) = isequal(a.held, b.held)
isequal(a::Option, ::Missing) = a.held === missing
isequal(::Missing, b::Option) = b.held === missing
hash(x::Option, h::UInt) = hash(x.held, h)

# The order: sorting's is total, a missing value last, as Julia sorts `missing`; a comparison of two values is missing
# where one is (`>` and `>=` are Base's own, by `<` and `<=`)
isless(a::Option{T}, b::Option{T}) where {T} = (x = a.held; y = b.held; x !== missing && (y === missing || isless(x, y)))
for f in (:<, :<=)
    @eval begin
        $f(a::Option, b::Option) = (x = a.held; y = b.held; x === missing || y === missing ? _none(Bool) : Option{Bool}($f(x, y)))
        $f(a::Option, b) = (x = a.held; x === missing ? _none(Bool) : Option{Bool}($f(x, b)))
        $f(a, b::Option) = (y = b.held; y === missing ? _none(Bool) : Option{Bool}($f(a, y)))
        $f(::Option, ::Missing) = _none(Bool)
        $f(::Missing, ::Option) = _none(Bool)
    end
end
# Base's `min` and `max` would answer by `isless`: a missing value the largest
for f in (:min, :max)
    @eval $f(a::Option, b::Option) = throw(MethodError($f, (a, b)))
end

# Printed as its value or `missing` where the type is known (an array's element, a struct's field), with the type elsewhere
print(io::IO, x::Option) = print(io, x.held)
function show(io::IO, x::Option{T}) where {T}
    inner = IOContext(io, :typeinfo => T)
    io_typeinfo(io) === Option{T} && return show(inner, x.held)
    show(io, typeof(x.held) === T ? Option : Option{T})
    print(io, "(")
    show(inner, x.held)
    print(io, ")")
end

Broadcast.broadcastable(x::Option) = Ref(x)

"The cells of an array of `Option{T}` as plain code reads them, `Union{Missing, T}`, without a copy."
struct _PlainCells{T,N,A<:AbstractArray{Option{T},N}} <: AbstractArray{Union{Missing,T},N}
    cells::A
end
size(u::_PlainCells) = size(u.cells)
axes(u::_PlainCells) = axes(u.cells)
IndexStyle(::Type{<:_PlainCells{T,N,A}}) where {T,N,A} = IndexStyle(A)
@propagate_inbounds getindex(u::_PlainCells, i::Int...) = u.cells[i...].held
skipmissing(v::AbstractArray{Option{T},N}) where {T,N} = SkipMissing(_PlainCells{T,N,typeof(v)}(v))

_eq_option(a, b) = (a isa Option ? (x = a.held; x !== missing && x == b) : (y = b.held; y !== missing && a == y))::Bool
==(x, y) = x isa Option || y isa Option ? _eq_option(x, y) : x === y
isequal(x, y) = x isa Option || y isa Option ? isequal(x isa Option ? x.held : x, y isa Option ? y.held : y)::Bool : (x == y)::Bool
