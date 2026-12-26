# The probe's `Option{T}` (E-1013, part 1): the design's type with the methods it needs, to test claims on. Not the library's text.
module Options
export Option

"A value of type `T` that may be missing. `Option{Float64}(1.5)`, `Option{Float64}(missing)`; `x[]` is the value, an error where it is missing."
struct Option{T}
    held::Union{Missing,T}          # never read by a user; a value that is itself `missing` cannot be told apart, so `T` may not hold one
    global some(::Type{T}, x::T) where {T} = new{T}(x)
    global none(::Type{T}) where {T} = new{T}(missing)
end
@noinline novalue() = throw(ArgumentError("an `Option{T}` says itself that a value may be missing: `T` is the type of a value that is there"))
Option{T}(x::T) where {T} = Missing <: T ? novalue() : some(T, x)
Option{T}(::Missing) where {T} = Missing <: T ? novalue() : none(T)
Option{T}(x) where {T} = Option{T}(convert(T, x)::T)
Option{T}(x::Option{T}) where {T} = x
Option{T}(x::Option) where {T} = (v = x.held; v === missing ? none(T) : Option{T}(convert(T, v)::T))
Option(x::T) where {T} = Option{T}(x)

# written as a plain value, or as `missing`: in an array, a field, a declared result
Base.convert(::Type{Option{T}}, x::Option{T}) where {T} = x
Base.convert(::Type{Option{T}}, x) where {T} = Option{T}(x)
# back to plain code's union
Base.convert(::Type{Union{Missing,T}}, x::Option{T}) where {T} = x.held

"A value that may be missing was used as one that is there."
struct MissingValueError <: Exception; T::Type; end
Base.showerror(io::IO, e::MissingValueError) = print(io, "the value is missing (an empty `Option{", e.T, "}`). Ask `ismissing(x)` before `x[]`, or say what a missing one counts as: `coalesce(x, …)`")
@noinline nothere(::Type{T}) where {T} = throw(MissingValueError(T))
Base.getindex(x::Option{T}) where {T} = (v = x.held; v === missing ? nothere(T) : v)
Base.ismissing(x::Option) = x.held === missing
Base.coalesce(x::Option{T}, d) where {T} = (v = x.held; v === missing ? convert(T, d)::T : v)
Base.coalesce(x::Option{T}, d::Option{T}) where {T} = x.held === missing ? d : x
Base.coalesce(x::Option{T}, ::Missing) where {T} = x.held
Base.map(f, x::Option{T}) where {T} = (S = Base.promote_op(f, T); v = x.held; v === missing ? none(S) : Option{S}(f(v)))

# equal as the values they hold; two missing ones are equal; a plain value and `missing` compare as the `Option` they would make
Base.:(==)(a::Option, b::Option) = (x = a.held; y = b.held; x === missing ? y === missing : y !== missing && x == y)
Base.:(==)(a::Option, b) = (x = a.held; x !== missing && x == b)
Base.:(==)(a, b::Option) = (y = b.held; y !== missing && a == y)
Base.:(==)(a::Option, ::Missing) = a.held === missing
Base.:(==)(::Missing, b::Option) = b.held === missing
Base.isequal(a::Option, b::Option) = isequal(a.held, b.held)
Base.isequal(a::Option, b) = isequal(a.held, b)
Base.isequal(a, b::Option) = isequal(a, b.held)
Base.hash(x::Option, h::UInt) = hash(x.held, h)
# the order that sorting uses: missing last, as Julia sorts `missing`
Base.isless(a::Option{T}, b::Option{T}) where {T} = (x = a.held; y = b.held; x !== missing && (y === missing || isless(x, y)))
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

holds(@nospecialize(T)) = T isa DataType && (T <: Option ? T.parameters[1] : T <: AbstractArray && eltype(T) isa DataType && eltype(T) <: Option ? eltype(T).parameters[1] : nothing)
function hint(io, e, argtypes, kwargs)
    k = findfirst(t -> !(holds(t) isa Union{Nothing,Bool}), collect(argtypes)); k === nothing && return
    T = holds(argtypes[k])
    print(io, "\nA value of `Option{", T, "}` may be missing, so it is no `", T, "`. A column: `dropmissing(t, :name)`, `skipmissing(v)`, or `coalesce.(v, x)` with what a missing cell counts as. ",
          "One value: `x[]` after `ismissing(x)`. For a package that takes `missing`: `convert(Vector{Union{Missing, ", T, "}}, v)`.")
end
function __init__(); Base.Experimental.register_error_hint(hint, MethodError); end
end
