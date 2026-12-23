# E-946: the plain layer (rule 20's `OldPkg`): Statistics as it is, and its core at real numbers forwarding to the trait layer.
include(joinpath(@__DIR__, "../../arch/stat/original.jl"))
Core.eval(Statistics, quote
    using ..TraitWorld: Dynamic, Callable, Iterable
    import ..TraitStatistics as TS
    const R64 = Union{Int8, Int16, Int32, Int64, Int128, UInt8, UInt16, UInt32, UInt64, UInt128}
    const Reals = Union{R64, Float16, Float32, Float64}
    floats(::Type{<:R64}) = Float64
    floats(::Type{F}) where {F} = F
    boxed(f, X) = (T = Base.promote_op(f, X); isconcretetype(T) && T <: Reals && isconcretetype(X) ? Dynamic{Callable{Tuple{X}, T}}(f) : nothing)
    floated(f, X) = (T = Base.promote_op(f, X); isconcretetype(T) && T <: Reals && isconcretetype(X) ? Dynamic{Callable{Tuple{X}, floats(T)}}(x -> TS.asfloat(f(x))) : nothing)
    it(t::Tuple{X, Vararg{X}}) where {X} = Dynamic{Iterable{X}}(collect(X, t))     # (a tuple is no member of `Iterable`)
    mean(A::Vector{Union{}}; dims = :) = _mean(identity, A, dims)
    # (each forwards at real numbers and `dims = :`; anything else is the old method's)
    mean(A::Vector{<:Reals}; dims = :) = dims === (:) ? TS.mean(A) : _mean(identity, A, dims)
    mean(t::Tuple{T, Vararg{T}}) where {T <: Reals} = TS.mean(it(t))
    mean(r::AbstractRange{<:Reals}) = TS.mean(r)
    mean(f, A::Vector{X}; dims = :) where {X} = (b = floated(f, X); dims === (:) && b !== nothing ? TS.mean(b, A) : _mean(f, A, dims))
    mean(f, t::Tuple{X, Vararg{X}}) where {X} = (b = floated(f, X); b === nothing ? invoke(mean, Tuple{Any, Any}, f, t) : TS.mean(b, it(t)))
    fits(T, m) = m isa floats(T)
    var(t::Tuple{T, Vararg{T}}; corrected::Bool = true, mean = nothing) where {T <: Reals} =
        mean === nothing ? TS.var(it(t); corrected) : fits(T, mean) ? TS.varm(it(t), mean, corrected) : _var(t, corrected, mean)
    var(A::Vector{T}; corrected::Bool = true, mean = nothing, dims = :) where {T <: Reals} =
        dims !== (:) ? _var(A, corrected, mean, dims) : mean === nothing ? TS.var(A; corrected) : fits(T, mean) ? TS.varm(A, mean, corrected) : _var(A, corrected, mean, dims)
    varm(A::Vector{T}, m::Number; corrected::Bool = true) where {T <: Reals} = fits(T, m) ? TS.varm(A, m, corrected) : _varm(A, m, corrected, :)
    varm(t::Tuple{T, Vararg{T}}, m; corrected::Bool = true) where {T <: Reals} = fits(T, m) ? TS.varm(it(t), m, corrected) : _var(t, corrected, m)
    varm(v::AbstractRange{T}, m) where {T <: Reals} = fits(T, m) && length(v) isa Int ? TS.varm(v, m) : range_varm(v, m)
    var(v::AbstractRange{<:Reals}) = length(v) isa Int ? TS.var(v) : invoke(var, Tuple{AbstractRange}, v)
    std(A::Vector{T}; corrected::Bool = true, mean = nothing, dims = :) where {T <: Reals} =
        dims === (:) && mean === nothing ? TS.std(A; corrected) : _std(A, corrected, mean, dims)
    std(t::Tuple{T, Vararg{T}}; corrected::Bool = true, mean = nothing) where {T <: Reals} = mean === nothing ? TS.std(it(t); corrected) : sqrt(var(t; corrected, mean))
    stdm(t::Tuple{T, Vararg{T}}, m; corrected::Bool = true) where {T <: Reals} = fits(T, m) ? TS.stdm(it(t), m, corrected) : sqrt(var(t; corrected, mean = m))
    middle(x::R64) = TS.middle(x)
    middle(x::Union{Float16, Float32, Float64}) = TS.middle(x)
    middle(x::T, y::T) where {T <: Reals} = TS.middle(x, y)
    middle(a::Vector{<:Reals}) = TS.middle(a)
    middle(a::AbstractRange{<:Reals}) = TS.middle(a)
    median!(v::Vector{<:Reals}) = TS.median!(v)
    median(t::Tuple{T, Vararg{T}}) where {T <: Reals} = TS.median(it(t))
    median(v::Vector{<:Reals}; dims = :) = dims === (:) ? TS.median(v) : _median(v, dims)
    median(r::AbstractRange{<:Reals}) = TS.median(r)
    median(f::Function, v::Vector{X}) where {X} = (b = boxed(f, X); b === nothing ? median!(f.(v)) : TS.median(b, v))
end)
