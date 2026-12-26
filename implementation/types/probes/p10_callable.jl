# P10: Callable{A,S}: every function is a member of every instance (traits §9). What the bound says, and what a box
# at one signature is to another signature.
include("common.jl")
tr(() -> typeof(sin) <: Callable{Tuple{String}, Missing}, "typeof(sin) <: Callable{Tuple{String},Missing}")
tr(() -> Dynamic{Callable{Tuple{String}, Missing}}(sin), "box sin at (String)->Missing")
d = Dynamic{Callable{Tuple{Real}, Real}}(abs)
tr(() -> d(1), "box at (Real)->Real called at Int")
tr(() -> d isa Callable{Tuple{Int}, Real}, "that box isa Callable{Tuple{Int},Real}")
tr(() -> d isa Callable{Tuple{Real}, Any}, "that box isa Callable{Tuple{Real},Any}")
takes_int(f::Dynamic{Callable{Tuple{Int}, Real}}) = f(1)
tr(() -> takes_int(d), "a method at Dynamic{(Int)->Real} given it")
tr(() -> Dynamic{Callable{Tuple{Int}, Float64}}(x -> x + 1)(1), "box (Int)->Float64 of x->x+1, called")
tr(() -> Dynamic{Callable{Tuple{Real}, Real}}(x::Int -> x)(1), "box (Real)->Real of x::Int->x")
both(x::Int) = 1; both(x::Float64) = 2.0
tr(() -> Dynamic{Callable{Tuple{Union{Int, Float64}}, Real}}(both)(1), "box (Union{Int,Float64})->Real of two methods")
tr(() -> Dynamic{Callable{Tuple{Real}, Real}}(both), "box (Real)->Real of the same")
sel(f::Callable{Tuple{Int}, Int}) = :int
sel(f::Callable{Tuple{String}, String}) = :string
tr(() -> sel(x -> x), "two methods that differ in the signature")
apply(f::Callable{Tuple{T}, S}, x::T) where {T, S} = S
tr(() -> apply(sin, 1.0), "S of Callable{Tuple{T},S} at a plain function")
