# by.jl : memberships that forward by a field, at the sets with the longer lists; and the operations at the type where the value is boxed.
using TraitWorld; TraitWorld.report_pirates!(false)
module B; using TraitWorld
    struct A1; v::Float64; end; struct A2; v::Int; end; struct A3; v::String; end; struct A4; v::Int; end; struct A5; v::Int8; end
    one1(x::T) where {T <: FloatLike} = one(T); eps1(x::T) where {T <: FloatLike} = eps(T); neg(x::T) where {T <: FloatLike} = -x; div2(x::T) where {T <: FloatLike} = x / 2; big1(x::T) where {T <: Bounded} = typemax(T)
end
for (X, S) in ((:FloatLike, :A1), (:IntegerLike, :A2), (:Comparable, :A3), (:Arithmetic, :A4), (:Bounded, :A5))
    n = length(methods(-)) + length(methods(+)) + length(methods(/)); r = try Core.eval(B, :(@implement $X $S by v)); "member" catch e; "refused: " * first(replace(sprint(showerror, e), "\n" => " "), 260) end
    println(S, " in ", X, " by v: ", r, "; methods of + - / left behind: ", length(methods(-)) + length(methods(+)) + length(methods(/)) - n)
end
for f in (:one1, :eps1, :neg, :div2), x in (1.5, Dynamic{FloatLike}(1.5), Compiled{FloatLike}(1.5)); println(f, " at ", typeof(x), ": ", try repr(Base.invokelatest(getglobal(B, f), x)) catch e; first(sprint(showerror, e), 90) end); end
println("typemax(T) at a box: ", try repr(B.big1(Dynamic{Bounded}(Int8(1)))) catch e; first(sprint(showerror, e), 90) end)
