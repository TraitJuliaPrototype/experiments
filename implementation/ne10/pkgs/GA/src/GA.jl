# ne10, gate n231: a checked package with a keyword function, a function to give away and a method of Base's `==`
module GA
using TraitWorld
@enforce_fully_typed @trait_module
export kf, inc, K
kf(x::Int; k::Int = 1, s::String = "")::Int = x + helper(k) + length(s)
helper(k) = k
inc(x::Int)::Int = step1(x)
step1(x) = x + 1
struct K; x::Int; end
Base.:(==)(a::K, b::K)::Bool = same(a.x, b.x)
same(a, b) = a === b
end
