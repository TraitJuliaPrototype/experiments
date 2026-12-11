using Traits
const CALLED = Any[]
hook(@nospecialize(T), @nospecialize(X)) = (push!(CALLED, T); nothing)
ccall(:jl_set_member_hook, Cvoid, (Any,), hook)
@trait Sized92
struct W92{P}; x::P; end
sz92(w::W92) = 1
twice92(x::Sized92) = 2 * sz92(x)
@implement Sized92 W92{P} where {P}
twice92(Base.inferencebarrier(W92(Int8(1))))
twice92(Base.inferencebarrier(W92(Int16(1))))
println("two top-level dynamic calls: ", CALLED)
@generated function gen(::Type{T}) where {T}
    n = twice92(Base.inferencebarrier(W92(Int32(1))))
    return :($n)
end
empty!(CALLED); gen(Int); println("a generator's first dynamic call at a new member: ", CALLED)
