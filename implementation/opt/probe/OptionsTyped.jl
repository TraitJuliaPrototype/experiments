# The probe's `Option{T}` (E-1013, part 1): the design's type with the methods it needs, to test claims on. Not the library's text.
# `Options.jl`, its core as a fully typed module and the rest beside it (for `typed.jl`).
module Options
using TraitWorld
@enforce_fully_typed @trait_module
export Option
public value, valueor, isthere, empty

"A value of type `T` that may be missing. `Option{Float64}(1.5)`, `Option{Float64}(missing)`; `x[]` is the value, an error where it is missing."
struct Option{T}
    held::Union{Missing,T}          # never read by a user; a value that is itself `missing` cannot be told apart, so `T` may not hold one
    global some(::Type{T}, x::T) where {T} = new{T}(x)
    global none(::Type{T}) where {T} = new{T}(missing)
end
@noinline novalue() = throw(ArgumentError("an `Option{T}` says itself that a value may be missing: `T` is the type of a value that is there"))
(Option{T}(x::T)::Option{T}) where {T} = Missing <: T ? novalue() : some(T, x)
(Option{T}(::Missing)::Option{T}) where {T} = Missing <: T ? novalue() : none(T)
"A value that may be missing was used as one that is there."
struct MissingValueError <: Exception; T::Type; end
@noinline nothere(::Type{T}) where {T} = throw(MissingValueError(T))
(Base.getindex(x::Option{T})::T) where {T} = (v = x.held; v === missing ? nothere(T) : v)
Base.ismissing(x::Option)::Bool = x.held === missing
(Base.coalesce(x::Option{T}, d::T)::T) where {T} = (v = x.held; v === missing ? d : v)
(Base.coalesce(x::Option{T}, d::Option{T})::Option{T}) where {T} = x.held === missing ? d : x
(Base.coalesce(x::Option{T}, ::Missing)::Union{Missing,T}) where {T} = x.held
(Option(x::T)::Option{T}) where {T} = Option{T}(x)
# the same under names of the module's own, whose results it declares: generic code of a checked package reads an `Option{T}` by them
(value(x::Option{T})::T) where {T} = x[]
(empty(::Type{Option{T}})::Option{T}) where {T} = Option{T}(missing)
isthere(x::Option)::Bool = x.held !== missing
(valueor(x::Option{T}, d::T)::T) where {T} = (v = x.held; v === missing ? d : v)
(Base.convert(::Type{Option{T}}, x::Option{T})::Option{T}) where {T} = x
(Base.convert(::Type{Option{T}}, x::T)::Option{T}) where {T} = Option{T}(x)
(Base.convert(::Type{Option{T}}, x::Missing)::Option{T}) where {T} = Option{T}(x)
# equal as the values they hold; two missing ones are equal; a plain value and `missing` compare as the `Option` they would make
(Base.:(==)(a::Option{T}, b::Option{T})::Bool) where {T <: Base.Equatable} = (x = a.held; y = b.held; x === missing ? y === missing : y !== missing && x == y)
(Base.:(==)(a::Option{T}, b::T)::Bool) where {T <: Base.Equatable} = (x = a.held; x !== missing && x == b)
(Base.:(==)(a::T, b::Option{T})::Bool) where {T <: Base.Equatable} = (y = b.held; y !== missing && a == y)
Base.:(==)(a::Option, ::Missing)::Bool = a.held === missing
Base.:(==)(::Missing, b::Option)::Bool = b.held === missing
Base.isequal(a::Option, b::Option)::Bool = isequal(a.held, b.held)
Base.isequal(a::Option, b)::Bool = isequal(a.held, b)
Base.isequal(a, b::Option)::Bool = isequal(a, b.held)
Base.hash(x::Option, h::UInt)::UInt = hash(x.held, h)
# the order that sorting uses: missing last, as Julia sorts `missing`
(Base.isless(a::Option{T}, b::Option{T})::Bool) where {T <: Base.Comparable} = (x = a.held; y = b.held; x !== missing && (y === missing || isless(x, y)))
end
# the ordinary layer: conversions between types, printing, plain code
import .Options: Option, none, some, MissingValueError
# a `T` that is no member of the trait (a `Date`, an array, a type of a plain package) has the same methods, not checked
Base.:(==)(a::Option, b::Option)::Bool = (x = a.held; y = b.held; x === missing ? y === missing : y !== missing && x == y)
Base.:(==)(a::Option, b)::Bool = (x = a.held; x !== missing && x == b)
Base.:(==)(a, b::Option)::Bool = (y = b.held; y !== missing && a == y)
(Base.isless(a::Option{T}, b::Option{T})::Bool) where {T} = (x = a.held; y = b.held; x !== missing && (y === missing || isless(x, y)))
Base.coalesce(x::Option{T}, d) where {T} = coalesce(x, convert(T, d)::T)
Option{T}(x) where {T} = Option{T}(convert(T, x)::T)
Option{T}(x::Option) where {T} = (v = x.held; v === missing ? none(T) : Option{T}(convert(T, v)::T))

# written as a plain value, or as `missing`: in an array, a field, a declared result
Base.convert(::Type{Option{T}}, x) where {T} = Option{T}(x)
# back to plain code's union
Base.convert(::Type{Union{Missing,T}}, x::Option{T}) where {T} = x.held

Base.showerror(io::IO, e::MissingValueError) = print(io, "the value is missing (an empty `Option{", e.T, "}`). Ask `ismissing(x)` before `x[]`, or say what a missing one counts as: `coalesce(x, …)`")
Base.map(f, x::Option{T}) where {T} = (S = Base.promote_op(f, T); v = x.held; v === missing ? none(S) : Option{S}(f(v)))
# no comparison: Base's `<` falls back to `isless`, so it is taken back. `taken_out` has no method, on purpose
function taken_out end
for f in (:<, :min, :max)
    @eval Base.$f(a::Option, b::Option) = taken_out($f, a, b)
    @eval Base.$f(a::Option, b) = taken_out($f, a, b)
    @eval Base.$f(a, b::Option) = taken_out($f, a, b)
end

# printing: as the value or `missing` where the type is known, with the type elsewhere
Base.print(io::IO, x::Option) = print(io, x.held)
function Base.show(io::IO, x::Option{T}) where {T}
    inner = IOContext(io, :typeinfo => T)
    get(io, :typeinfo, Any) === Option{T} && return show(inner, x.held)
    typeof(x.held) === T ? print(io, "Option(") : print(io, "Option{", T, "}(")
    show(inner, x.held)
    print(io, ")")
end

"The column `v` as plain code reads it, without a copy: its cells are of `Union{Missing, T}`."
struct AsUnion{T,V<:AbstractVector{Option{T}}} <: AbstractVector{Union{Missing,T}}; v::V; end
Base.size(u::AsUnion) = size(u.v)
Base.IndexStyle(::Type{<:AsUnion}) = IndexLinear()
Base.@propagate_inbounds Base.getindex(u::AsUnion, i::Int) = u.v[i].held
# Base's own iterator over it: its sum is pairwise, its indices are `v`'s
Base.skipmissing(v::AbstractVector{Option{T}}) where {T} = Base.SkipMissing(AsUnion{T,typeof(v)}(v))

