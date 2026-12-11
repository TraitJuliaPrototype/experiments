using Traits
const CALLED = Any[]
hook(@nospecialize(T), @nospecialize(X)) = (push!(CALLED, T); nothing)
ccall(:jl_set_member_hook, Cvoid, (Any,), hook)
@trait Sized92
struct W92{P}; x::P; end
sz92(w::W92) = 1
twice92(x::Sized92) = 2 * sz92(x)
@implement Sized92 W92{P} where {P}
f() = twice92(Base.inferencebarrier(W92(Int64(1))))
f(); println("a compiled function's dynamic call: ", CALLED); empty!(CALLED)
@generated function gen(::Type{T}) where {T}
    x = Base.inferencebarrier(W92(Int32(1)))
    Core.println("in the generator: method cache has it? ", ccall(:jl_method_lookup_by_tt, Any, (Any, UInt, Any), Tuple{typeof(twice92), W92{Int32}}, Base.get_world_counter(), nothing) !== nothing)
    n = twice92(x)
    return :($n)
end
gen(Int); println("a generator's dynamic call: ", CALLED)
println(code_lowered(gen, (Type{Int},)))
