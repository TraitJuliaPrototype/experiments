# 521: a trait module's bounded check where another argument's variable is bounded by a family (`V<:Vector`): is the call outside
# the contract refused?
using TraitWorld
module P
using TraitWorld
export Sh, Add, A, area
@trait Sh begin; area(s::Self)::Float64; end
struct A; end
area(::A) = 1.0
@implement Sh A
end
using .P
const K = Ref(0)
for d in ["f(x::S, v::V) where {S<:Sh, V<:Vector} = sin(x)", "f(x::S, v::V) where {S<:Sh, V<:Vector} = x.field", "f(x::Sh, v::V) where {V<:Vector} = sin(x)", "f(x::S, v::V) where {S<:Sh, V<:Vector{<:Sh}} = sin(x)",
          "f(x::S, v::V) where {S<:Sh, V<:Matrix} = sin(x)", "f(x::S, r::V) where {S<:Sh, V<:Ref} = sin(x)", "f(x::S, r::V) where {S<:Sh, V<:Set} = sin(x)", "f(x::S, r::V) where {S<:Sh, V<:Dict} = sin(x)", "f(x::S, r::V) where {S<:Sh, V<:AbstractVector} = sin(x)",
          "f(x::S, r::V) where {S<:Sh, V<:Real} = sin(x)", "f(x::S, v::Vector) where {S<:Sh} = sin(x)", "f(x::S, v::V) where {S<:Sh, V<:Vector} = area(x) + sin(v[1])", "f(x::S, v::V) where {S<:Sh, V<:Vector} = area(x) + area(v[1])",
          "f(x::S, v::V) where {S<:Sh, V<:Vector{<:Sh}} = area(x) + area(v[1])", "f(x::S, r::V) where {S<:Sh, V<:Base.RefValue} = sin(x)"]
    r = try Core.eval(Main, Meta.parse("module M$(K[] += 1)\nusing TraitWorld, Main.P\n@trait_module\n$d\nend")); "accepted" catch e; e isa LoadError && (e = e.error); string("refused: ", nameof(typeof(e))) end
    println(rpad(d, 86), r)
end
