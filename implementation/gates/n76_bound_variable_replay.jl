# Gate (compiler §5.5): a membership replays the methods whose variable another argument binds to the set. A generic
# method such as `_setindex!(::Array{T}, ::T, ::Int) where T` names no set, yet bound to the set by the array, its
# argument takes the set's members: code compiled before the membership, at a call that found no method or a less
# specific one, ends with it. Fails on `next` 27f925b599 (the store of a type value compiled before its membership
# keeps its MethodError; the generic method's caller keeps the fallback).
#     julia --project=experiments/implementation n76_bound_variable_replay.jl
using Traits
include("util.jl")

@trait X76
struct M76 end
struct V76 end

store_value() = (v = Vector{X76}(undef, 1); v[1] = M76; v)       # Base's _setindex!(::Array{T}, ::T, ::Int)
store_instance() = (v = Vector{X76}(undef, 1); v[1] = V76(); v)
gen(a::Vector{T}, x::T) where {T} = :generic                     # the first argument binds the variable
gen(a::Vector, x) = :fallback
call_gen() = gen(Vector{X76}(undef, 0), M76)
call_gen2() = gen(Vector{X76}(undef, 0), V76())

@assert (try store_value(); false; catch; true; end) "before the membership: no method"
@assert (try store_instance(); false; catch; true; end) "before the membership: no conversion"
@assert call_gen() === :fallback && call_gen2() === :fallback "before the membership: the fallback"

@implement X76 Type{M76}
@implement X76 V76

@assert store_value()[1] === M76 "the store compiled before the type value's membership"
@assert store_instance()[1] === V76() "the store compiled before the type's membership"
@assert call_gen() === :generic "the generic method, more specific, at the type value"
@assert call_gen2() === :generic "the generic method, more specific, at the instance"
println("n76_bound_variable_replay: OK")
