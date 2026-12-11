using Traits
const CHECKED92 = Any[]
const CALLED = Any[]
function hook92(@nospecialize(T), @nospecialize(X))
    push!(CALLED, (T, ccall(:jl_is_in_pure_context, Int8, ())))
    isempty(methods(sz92)) && error("no method of sz92")
    push!(CHECKED92, T)
    return nothing
end
ccall(:jl_set_member_hook, Cvoid, (Any,), hook92)
@trait Sized92
struct W92{P}; x::P; end
sz92(w::W92) = 1
twice92(x::Sized92) = 2 * sz92(x)
@implement Sized92 W92{P} where {P}
@generated function gen92(::Type{T}) where {T}
    Core.println("generator runs, pure=", ccall(:jl_is_in_pure_context, Int8, ()))
    n = twice92(Base.inferencebarrier(W92(1)))
    Core.println("after dispatch")
    m = twice92(W92(1.0))
    return :($(n + m))
end
r = try gen92(Int) catch e; e end
println("r = ", repr(r), " CALLED ", CALLED, " CHECKED ", CHECKED92)
