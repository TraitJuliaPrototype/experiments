using Traits
const CALLED = Any[]
hook(@nospecialize(T), @nospecialize(X)) = (push!(CALLED, (T, ccall(:jl_is_in_pure_context, Int8, ()))); nothing)
ccall(:jl_set_member_hook, Cvoid, (Any,), hook)
@trait Sized92
struct W92{P}; x::P; end
sz92(w::W92) = 1
twice92(x::Sized92) = 2 * sz92(x)
@implement Sized92 W92{P} where {P}
r0 = twice92(Base.inferencebarrier(W92(Int8(1))))
println("top-level dynamic call at W92{Int8}: ", CALLED); empty!(CALLED)
@generated function gen(::Type{T}) where {T}
    n = twice92(Base.inferencebarrier(W92(Int16(1))))
    n2 = Base.invokelatest(twice92, Base.inferencebarrier(W92(Int32(1))))
    n3 = invoke(twice92, Tuple{Sized92}, W92(UInt8(1)))
    return :($(n + n2 + n3))
end
println(gen(Int), " in a generator: ", CALLED)
