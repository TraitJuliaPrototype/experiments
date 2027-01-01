# project: TraitWorld
# Gate (compiler §4.8, §4.10; E-1032, finding 1253): a membership of a type value, `Type{Any}` or `Type{Type{X}}`, ends the code that asked for it, when it comes and when it goes.
using TraitWorld
r(f) = try f() catch e; nameof(typeof(e)) end
@trait X begin; end
struct W{T<:X} end
m(::X) = :member; m(::Any) = :other
mt(::Type{T}) where T<:X = :under; mt(::Any) = :other
# each: the type value, and code that asks for it: an application, `isa`, `<:`, a call
for (k, S) in enumerate((Any, Type{X}, X, Int, Vector, Union{Int,String}, Type{Any}))
    @eval begin
        $(Symbol(:ap, k))() = W{Type{$S}}
        $(Symbol(:is, k))() = $S isa X
        $(Symbol(:su, k))() = Type{$S} <: X
        $(Symbol(:ca, k))() = m($S)
        $(Symbol(:mt, k))() = mt(Type{$S})
        $(Symbol(:dy, k))(x) = (x isa X, m(x))
        $(Symbol(:no, k))() = W{Type{$S}} === Int
    end
end
const Ss = (Any, Type{X}, X, Int, Vector, Union{Int,String}, Type{Any})
f(s, k) = getfield(@__MODULE__, Symbol(s, k))
ask(k) = Base.invokelatest() do
    S = Ss[k]
    (r(f(:ap, k)), r(f(:is, k)), r(f(:su, k)), r(f(:ca, k)), r(f(:mt, k)), r(() -> f(:dy, k)(S)), r(f(:no, k)))
end
out(S) = (:TypeError, false, false, :other, :other, (false, :other), :TypeError)
in_(S) = (W{Type{S}}, true, true, :member, :under, (true, :member), false)
for k in eachindex(Ss)
    S = Ss[k]
    @assert ask(k) === out(S) "$S before: $(ask(k))"
    for turn in 1:2
        Core.eval(@__MODULE__, :(@implement X Type{$S}))
        @assert ask(k) == Base.invokelatest(in_, S) "$S, a member (turn $turn): $(ask(k))"
        Base.invokelatest(delete_membership, X, Type{S})
        @assert ask(k) === out(S) "$S, taken back (turn $turn): $(ask(k))"
    end
end
println("n442_a_type_value_ends_code: OK")
