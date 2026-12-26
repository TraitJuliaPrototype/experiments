# a wrong value of our Julia, not of the engine (finding 1018): code compiled for a call whose argument is known by an open set inside a type
# (`Vector{T} where T<:Equatable`) is not ended by a method defined later at a type that is no member yet, and is not ended when the type joins.
# The insertion looks for the callers it meets by the members there are (`invalidate_missing_backedges`, `_invalidate_dispatch_backedges`), and the
# membership replays the methods that name its set, which `helper(::Vector{HT})` does not. With the membership before the method, or the method
# before the code, the answer is right.                                                          julia --project=<TraitWorld> late_method.jl
using TraitWorld
members(T) = @eval begin
    Base.:(==)(a::$T, b::$T)::Bool = a.x == b.x; Base.hash(a::$T, h::UInt)::UInt = hash(a.x, h)
    @implement Base.Equatable $T
end
struct H1; x::Int; end; struct H2; x::Int; end; struct H3; x::Int; end
for (n, H, order) in (("code, method, membership", H1, (:code, :method, :member)), ("code, membership, method", H2, (:code, :member, :method)), ("method, code, membership", H3, (:method, :code, :member)))
    h, g = Symbol("helper_", H), Symbol("g_", H)
    @eval ($h(x) = 1; $g(r) = $h(r[]::(Vector{T} where T<:Base.Equatable)))
    for s in order
        s === :code ? (@eval $g(Ref{Any}([1]))) : s === :method ? (@eval $h(x::Vector{$H}) = "s") : members(H)
    end
    a, b = @eval ($g(Ref{Any}([$H(1)])), $h([$H(1)]))
    println(rpad(n, 28), "through the call at the set: ", repr(a), ", directly: ", repr(b), a == b ? "" : "   WRONG VALUE")
end
