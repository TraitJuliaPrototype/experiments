# E-937: two copies of asis.jl in which signatures alone are changed (line => the new signature part), no body.
#   sigs.jl    bounds and results that shut out no type Statistics' documentation or tests use, or a type that could join by `@implement` (class b)
#   narrow.jl  added later: the bounds an author would reach for first, which shut some out (`FloatLike`, `Vector{T}`, `Int` dims): does the code pass where the surface exists?
#     python3 -I sigs.py
import re
src = open("asis.jl").read().split("\n")
def make(out, edits):
    L = list(src)
    for n, (a, b) in edits.items():
        m = re.match(r"^(\S.*\)::[^)]*?)( where \{.*\} =)$", b)      # (a result in the short form needs parentheses: `(f(x::T)::T) where {T} = …`)
        if m and n not in (1014, 1018): b = "(" + m[1] + ")" + m[2]
        ns = [n]
        assert a in L[n-1], (n, a, L[n-1]); L[n-1] = L[n-1].replace(a, b, 1)
    open(out, "w").write("\n".join(L)); print(out, len(edits), "signatures changed")
B = {
 44: ("mean(itr) =", "mean(itr::Iterable{T}) where {T} ="),
 61: ("mean(f, itr)", "mean(f, itr::Iterable{T}) where {T}"),
 200: ("where T", "where {T <: Arithmetic}"),
 211: ("var(iterable;", "var(iterable::Iterable{T};"),
 397: ("varm(iterable, m; corrected::Bool=true) =", "varm(iterable::Iterable{T}, m; corrected::Bool=true) where {T} ="),
 476: ("std(iterable; corrected::Bool=true, mean=nothing) =", "std(iterable::Iterable{T}; corrected::Bool=true, mean=nothing) where {T} ="),
 506: ("stdm(iterable, m; corrected::Bool=true) =", "stdm(iterable::Iterable{T}, m; corrected::Bool=true) where {T} ="),
 788: ("middle(x::Union{Bool,Int8,Int16,Int32,Int64,Int128,UInt8,UInt16,UInt32,UInt64,UInt128}) =", "middle(x::T)::Float64 where {T <: Union{Bool,Int8,Int16,Int32,Int64,Int128,UInt8,UInt16,UInt32,UInt64,UInt128}} ="),
 790: ("middle(x::AbstractFloat) =", "middle(x::T)::T where {T <: AbstractFloat} ="),
 791: ("middle(x::Number) =", "middle(x::T) where {T <: Arithmetic} ="),
 799: ("middle(x::Number, y::Number) =", "middle(x::T, y::S) where {T <: Arithmetic, S <: Arithmetic} ="),
 824: ("middle(a::AbstractArray) =", "middle(a::Reiterable{T}) where {T <: Comparable} ="),
 883: ("median(itr) =", "median(itr::Iterable{T}) where {T} ="),
 905: ("median(r::AbstractRange{<:Real}) =", "median(r::AbstractRange{T}) where {T <: Real} ="),
 1133: ("quantile(itr, p; sorted::Bool=false, alpha::Real=1.0, beta::Real=alpha) =", "quantile(itr::Iterable{T}, p; sorted::Bool=false, alpha::Real=1.0, beta::Real=alpha) where {T} ="),
}
B[211] = ("var(iterable; corrected::Bool=true, mean=nothing) =", "var(iterable::Iterable{T}; corrected::Bool=true, mean=nothing) where {T} =")
make("sigs.jl", B)
F = "where {T <: FloatLike}"
N = {
 44: ("mean(itr) =", f"mean(itr::Iterable{{T}})::T {F} ="),
 61: ("mean(f, itr)", f"mean(f::Callable{{Tuple{{T}}, T}}, itr::Iterable{{T}})::T {F}"),
 104: ("mean(f, A::AbstractArray; dims=:) =", f"mean(f::Callable{{Tuple{{T}}, T}}, A::Vector{{T}}; dims::Colon=:)::T {F} ="),
 106: ("mean(f::Number, itr::Number)", f"mean(f::T, itr::T) {F}"),
 145: ("mean!(R::AbstractArray, A::AbstractArray)", f"mean!(R::Vector{{T}}, A::Matrix{{T}})::Vector{{T}} {F}"),
 179: ("mean(A::AbstractArray; dims=:) =", f"mean(A::Vector{{T}}; dims::Colon=:)::T {F} ="),
 181: ("_mean_promote(x::T, y::S) where {T,S} =", "_mean_promote(x::T, y::S)::T where {T <: FloatLike, S <: FloatLike} ="),
 184: ("_mean(f, A::AbstractArray, dims::Dims=:) where Dims", f"_mean(f::Callable{{Tuple{{T}}, T}}, A::Vector{{T}}, dims::Colon=:)::T {F}"),
 200: ("where T", "where {T <: FloatLike}"),
 208: ("realXcY(x::Real, y::Real) =", f"realXcY(x::T, y::T)::T {F} ="),
 211: ("var(iterable; corrected::Bool=true, mean=nothing) =", f"var(iterable::Iterable{{T}}; corrected::Bool=true, mean::Union{{Nothing,T}}=nothing)::T {F} ="),
 213: ("_var(iterable, corrected::Bool, mean)", "_var(iterable::Iterable{E}, corrected::Bool, mean::Union{Nothing,E})::E where {E <: FloatLike}"),
 255: ("centralizedabs2fun(m) =", f"centralizedabs2fun(m::T) {F} ="),
 256: ("centralize_sumabs2(A::AbstractArray, m) =", f"centralize_sumabs2(A::Vector{{T}}, m::T)::T {F} ="),
 340: ("varm(A::AbstractArray, m::AbstractArray; corrected::Bool=true, dims=:) =", f"varm(A::Matrix{{T}}, m::Matrix{{T}}; corrected::Bool=true, dims::Int=1)::Matrix{{T}} {F} ="),
 342: ("where {T} =", "where {T <: FloatLike} ="),
 345: ("varm(A::AbstractArray, m; corrected::Bool=true) =", f"varm(A::Vector{{T}}, m::T; corrected::Bool=true)::T {F} ="),
 347: ("_varm(A::AbstractArray{T}, m, corrected::Bool, ::Colon) where T", f"_varm(A::Vector{{T}}, m::T, corrected::Bool, ::Colon)::T {F}"),
 381: ("var(A::AbstractArray; corrected::Bool=true, mean=nothing, dims=:) =", f"var(A::Vector{{T}}; corrected::Bool=true, mean::Union{{Nothing,T}}=nothing, dims::Colon=:)::T {F} ="),
 390: ("_var(A::AbstractArray, corrected::Bool, mean, ::Colon)", f"_var(A::Vector{{T}}, corrected::Bool, mean::Union{{Nothing,T}}, ::Colon)::T {F}"),
 397: ("varm(iterable, m; corrected::Bool=true) =", f"varm(iterable::Iterable{{T}}, m::T; corrected::Bool=true)::T {F} ="),
 401: ("varm(v::AbstractRange, m::AbstractArray) =", f"varm(v::AbstractRange{{T}}, m::Vector{{T}}) {F} ="),
 402: ("varm(v::AbstractRange, m) =", f"varm(v::AbstractRange{{T}}, m::T)::T {F} ="),
 404: ("range_varm(v::AbstractRange, m)", f"range_varm(v::AbstractRange{{T}}, m::T)::T {F}"),
 415: ("var(v::AbstractRange)", f"var(v::AbstractRange{{T}})::T {F}"),
 462: ("std(A::AbstractArray; corrected::Bool=true, mean=nothing, dims=:) =", f"std(A::Vector{{T}}; corrected::Bool=true, mean::Union{{Nothing,T}}=nothing, dims::Colon=:)::T {F} ="),
 467: ("_std(A::AbstractArray, corrected::Bool, mean, ::Colon) =", f"_std(A::Vector{{T}}, corrected::Bool, mean::Union{{Nothing,T}}, ::Colon)::T {F} ="),
 476: ("std(iterable; corrected::Bool=true, mean=nothing) =", f"std(iterable::Iterable{{T}}; corrected::Bool=true, mean::Union{{Nothing,T}}=nothing)::T {F} ="),
 503: ("stdm(A::AbstractArray, m::AbstractArray; corrected::Bool=true, dims=:) =", f"stdm(A::Matrix{{T}}, m::Matrix{{T}}; corrected::Bool=true, dims::Int=1)::Matrix{{T}} {F} ="),
 506: ("stdm(iterable, m; corrected::Bool=true) =", f"stdm(iterable::Iterable{{T}}, m::T; corrected::Bool=true)::T {F} ="),
 531: ("unscaled_covzm(x::AbstractVector{<:Number})    =", f"unscaled_covzm(x::Vector{{T}})::T {F} ="),
 535: ("unscaled_covzm(x::AbstractVector, y::AbstractVector)", f"unscaled_covzm(x::Vector{{T}}, y::Vector{{T}})::T {F}"),
 549: ("covzm(x::AbstractVector; corrected::Bool=true) =", f"covzm(x::Vector{{T}}; corrected::Bool=true)::T {F} ="),
 558: ("covzm(x::AbstractVector, y::AbstractVector; corrected::Bool=true) =", f"covzm(x::Vector{{T}}, y::Vector{{T}}; corrected::Bool=true)::T {F} ="),
 572: ("covm(x::AbstractVector, xmean; corrected::Bool=true) =", f"covm(x::Vector{{T}}, xmean::T; corrected::Bool=true)::T {F} ="),
 576: ("covm(x::AbstractVector, xmean, y::AbstractVector, ymean; corrected::Bool=true) =", f"covm(x::Vector{{T}}, xmean::T, y::Vector{{T}}, ymean::T; corrected::Bool=true)::T {F} ="),
 588: ("cov(x::AbstractVector; corrected::Bool=true) =", f"cov(x::Vector{{T}}; corrected::Bool=true)::T {F} ="),
 597: ("cov(X::AbstractMatrix; dims::Int=1, corrected::Bool=true) =", f"cov(X::Matrix{{T}}; dims::Int=1, corrected::Bool=true)::Matrix{{T}} {F} ="),
 608: ("cov(x::AbstractVector, y::AbstractVector; corrected::Bool=true)", f"cov(x::Vector{{T}}, y::Vector{{T}}; corrected::Bool=true)::T {F}"),
 623: ("cov(X::AbstractVecOrMat, Y::AbstractVecOrMat; dims::Int=1, corrected::Bool=true)", f"cov(X::Matrix{{T}}, Y::Matrix{{T}}; dims::Int=1, corrected::Bool=true)::Matrix{{T}} {F}"),
 638: ("clampcor(x::Real) =", f"clampcor(x::T)::T {F} ="),
 713: ("corm(x::AbstractVector, mx, y::AbstractVector, my)", f"corm(x::Vector{{T}}, mx::T, y::Vector{{T}}, my::T)::T {F}"),
 745: ("cor(x::AbstractVector{T}) where {T} =", f"cor(x::Vector{{T}})::T {F} ="),
 753: ("cor(X::AbstractMatrix; dims::Int=1) =", f"cor(X::Matrix{{T}}; dims::Int=1)::Matrix{{T}} {F} ="),
 760: ("cor(x::AbstractVector, y::AbstractVector)", f"cor(x::Vector{{T}}, y::Vector{{T}})::T {F}"),
 773: ("cor(x::AbstractVecOrMat, y::AbstractVecOrMat; dims::Int=1)", f"cor(x::Matrix{{T}}, y::Matrix{{T}}; dims::Int=1)::Matrix{{T}} {F}"),
 788: B[788], 790: B[790],
 791: ("middle(x::Number) =", f"middle(x::T)::T {F} ="),
 799: ("middle(x::Number, y::Number) =", f"middle(x::T, y::T)::T {F} ="),
 824: ("middle(a::AbstractArray) =", f"middle(a::Vector{{T}})::T {F} ="),
 826: ("middle(a::AbstractRange)", f"middle(a::AbstractRange{{T}})::T {F}"),
 836: ("median!(v::AbstractVector)", f"median!(v::Vector{{T}})::T {F}"),
 851: ("median!(v::AbstractArray) =", f"median!(v::Matrix{{T}})::T {F} ="),
 883: ("median(itr) =", f"median(itr::Iterable{{T}})::T {F} ="),
 899: ("median(v::AbstractArray; dims=:) =", f"median(v::Vector{{T}}; dims::Colon=:)::T {F} ="),
 903: ("_median(v::AbstractArray{T}, ::Colon) where {T} =", f"_median(v::Vector{{T}}, ::Colon)::T {F} ="),
 905: ("median(r::AbstractRange{<:Real}) =", f"median(r::AbstractRange{{T}})::T {F} ="),
 923: ("median(f::Function, v) =", f"median(f::Callable{{Tuple{{T}}, T}}, v::Vector{{T}})::T {F} ="),
 988: ("quantile!(q::AbstractArray, v::AbstractVector, p::AbstractArray;", "quantile!(q::Vector{T}, v::Vector{T}, p::Vector{T};"),
 989: ("alpha::Real=1.0, beta::Real=alpha)", f"alpha::Float64=1.0, beta::Float64=alpha)::Vector{{T}} {F}"),
 1005: ("quantile!(v::AbstractVector, p::Union{AbstractArray, Tuple{Vararg{Real}}};", "quantile!(v::Vector{T}, p::Vector{T};"),
 1006: ("alpha::Real=1., beta::Real=alpha)", f"alpha::Float64=1., beta::Float64=alpha)::Vector{{T}} {F}"),
 1013: ("quantile!(a::AbstractArray, p::Union{AbstractArray,Tuple{Vararg{Real}}};", "(quantile!(a::Matrix{T}, p::Vector{T};"),
 1014: ("alpha::Real=1.0, beta::Real=alpha) =", f"alpha::Float64=1.0, beta::Float64=alpha)::Vector{{T}}) {F} ="),
 1017: ("quantile!(q::AbstractArray, a::AbstractArray, p::Union{AbstractArray,Tuple{Vararg{Real}}};", "(quantile!(q::Vector{T}, a::Matrix{T}, p::Vector{T};"),
 1018: ("alpha::Real=1.0, beta::Real=alpha) =", f"alpha::Float64=1.0, beta::Float64=alpha)::Vector{{T}}) {F} ="),
 1021: ("quantile!(v::AbstractVector, p::Real; sorted::Bool=false, alpha::Real=1.0, beta::Real=alpha) =", f"quantile!(v::Vector{{T}}, p::T; sorted::Bool=false, alpha::Float64=1.0, beta::Float64=alpha)::T {F} ="),
 1025: ("_quantilesort!(v::AbstractVector, sorted::Bool, minp::Real, maxp::Real)", f"_quantilesort!(v::Vector{{T}}, sorted::Bool, minp::T, maxp::T)::Vector{{T}} {F}"),
 1045: ("_quantile(v::AbstractVector, p::Real; alpha::Real=1.0, beta::Real=alpha)", f"_quantile(v::Vector{{T}}, p::T; alpha::Float64=1.0, beta::Float64=alpha)::T {F}"),
 1133: ("quantile(itr, p; sorted::Bool=false, alpha::Real=1.0, beta::Real=alpha) =", f"quantile(itr::Iterable{{T}}, p::T; sorted::Bool=false, alpha::Float64=1.0, beta::Float64=alpha)::T {F} ="),
 1160: ("quantile(f::Function, v, p; sorted::Bool=false, alpha::Real=1.0, beta::Real=alpha) =", f"quantile(f::Callable{{Tuple{{T}}, T}}, v::Vector{{T}}, p::T; sorted::Bool=false, alpha::Float64=1.0, beta::Float64=alpha)::T {F} ="),
 1163: ("quantile(v::AbstractVector, p; sorted::Bool=false, alpha::Real=1.0, beta::Real=alpha) =", f"quantile(v::Vector{{T}}, p::T; sorted::Bool=false, alpha::Float64=1.0, beta::Float64=alpha)::T {F} ="),
}
make("narrow.jl", N)
