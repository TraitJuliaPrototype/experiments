using TraitWorld
println("engine compiled in: ", TraitWorld._BOUNDS_COMPILED); one(s, n) = first(replace(string(s), r"\s+" => " "), n)
include_string(Main, """
module Lie; using TraitWorld; export m1, m2
@declare m1(v::Vector{T})::Vector{T} where {T}
m1(v::Vector{T}) where {T} = Base.map(x -> 1, v)
@declare m2(v::Vector{T})::Vector{T} where {T}
m2(v::Vector{T}) where {T} = Base.map(x -> 1, v)::Vector{T}
end""")
include_string(Main, """
module UseLie; using TraitWorld; using ..Lie; @warn_not_fully_typed @trait_module; export u1, u2
u1(v::Vector{T}) where {T} = m1(v)
u2(v::Vector{T}) where {T} = m2(v)
end""")
Core.eval(Main, quote for f in (UseLie.u1, UseLie.u2); println(f, " at Vector{String}: ", try typeof(f(["a"])) catch e; one(sprint(showerror, e), 300) end); end end)
