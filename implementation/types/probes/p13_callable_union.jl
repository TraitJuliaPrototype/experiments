# P13: a Callable's argument type that is a union. A function with a method for each member of the union, and none
# that covers the union. Is it a Callable at the union?
include("common.jl")
const FM = Union{Float64, Missing}
dbl(x::Float64) = 2x
dbl(::Missing) = missing
one_m(x) = x                       # one method that covers every type
tr(() -> [dbl(x) for x in FM[1.0, missing]], "dbl over a Vector{Union{Float64,Missing}}")
tr(() -> hasmethod(dbl, Tuple{FM}), "hasmethod(dbl, Tuple{Union{Float64,Missing}})")
tr(() -> Dynamic{Callable{Tuple{FM}, FM}}(dbl), "box dbl at (Union)->Union")
tr(() -> Dynamic{Callable{Tuple{FM}, FM}}(one_m)(missing), "box x->x at (Union)->Union, called")
mapcol(f::Dynamic{Callable{Tuple{T}, S}}, v::Vector{T}) where {T, S} = S[f(x) for x in v]
tr(() -> mapcol(Dynamic{Callable{Tuple{FM}, FM}}(dbl), FM[1.0, missing]), "mapcol(box of dbl, column)")
tr(() -> Dynamic{Callable{Tuple{Float64}, Float64}}(dbl)(1.0), "box dbl at (Float64)->Float64, called")
both_sig = All{Callable{Tuple{Float64}, Float64}, Callable{Tuple{Missing}, Missing}}
tr(() -> (d = Dynamic{both_sig}(dbl); (d(1.0), d(missing))), "box dbl at both signatures (All)")
tr(() -> mapcol(Dynamic{both_sig}(dbl), FM[1.0, missing]), "mapcol given that box")
