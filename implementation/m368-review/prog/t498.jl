# Plain methods whose variable is bounded by another variable, defined with the library loaded (finding 498).
using TraitWorld
for s in ("r1(x::S) where {T<:Integer,S<:T} = 1", "r2(x::S) where {T,S<:T} = 1", "r3(x::T, y::S) where {T,S<:T} = 1", "r4(x::Vector{S}) where {T,S<:T} = 1", "r5(x::Vector{T}, y::S) where {T,S<:T} = 1")
    try Core.eval(Main, Meta.parse(s)); println("ok    ", s) catch e; println("ERROR ", s, "  ", split(sprint(showerror, e), '\n')[1], ", methods: ", try length(Base.invokelatest(methods, Base.invokelatest(getglobal, Main, Symbol(s[1:2])))) catch; "none" end) end
end
