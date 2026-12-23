# plain Julia (no library needed): a variable at an argument and as a bound in a type argument, compiled (finding 499)
f(x::T, y::Type{<:T}) where {T<:Number} = 1
s(x, y) = f(x, y)
println("dynamic ", Base.invokelatest(f, 1, Float64), "  compiled ", try s(1, Float64) catch e; typeof(e) end, "  ", try s(1, Real) catch e; typeof(e) end)
T = Tuple{typeof(f),Int,Type{Float64}}
println("under the signature ", T <: only(methods(f)).sig, "  intersection ", typeintersect(T, only(methods(f)).sig), "  lookup ", length(Base._methods_by_ftype(T, -1, Base.get_world_counter())), "  ", Base.infer_return_type(f, (Int, Type{Float64})))
