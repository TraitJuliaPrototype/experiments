# P26: the session's check at a signature that no method takes.
include("common.jl")
f1(x::Int)::Int = x + 1
tr(() -> hasmethod(f1, Tuple{String}), "hasmethod(f1, Tuple{String})")
tr(() -> TW.fully_typed(f1, (String,)), "fully_typed(f1, (String,))")
tr(() -> TW.fully_typed(f1, (Int,)), "fully_typed(f1, (Int,))")
g1(s::String)::Int = f1(s)
tr(() -> TW.fully_typed(g1, (String,)), "fully_typed(g1, (String,)): g1 calls f1(::String)")
tr(() -> g1("a"), "g1(\"a\")")
