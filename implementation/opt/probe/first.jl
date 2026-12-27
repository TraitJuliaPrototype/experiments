# plain code's first use: what a session compiles for ordinary work without `Option`
struct Pt; x::Int; y::Any; end
v = Any[1, 2.5, missing, "a", :b, 3//4]; println(v); println(unique(v)); println(count(ismissing, v)); println(sort(Any[3, 1.5, 2])); println([x == 1 for x in v]); println(Pt(1, 2.0), " ", (a = 1, b = missing))
u = [1.0, missing, 3.0]; println(sum(skipmissing(u)), u .> 2, coalesce.(u, 0), sort(u), maximum(skipmissing(u))); d = Dict{Any,Any}("a" => 1, 2 => missing); println(length(d), haskey(d, "a"))
using Statistics, LinearAlgebra; println(mean(skipmissing(u)), " ", [1 2; 3 4] \ [1, 2]); try; 1 + "a"; catch e; showerror(stdout, e); println(); end
