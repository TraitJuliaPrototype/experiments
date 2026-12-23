# Cause 5 run: a method at a variable under an intersection, called at the intersection's box (deviation T-200).   SETTING=off
using TraitWorld
f(a::V, b::V) where {V <: All{Arithmetic, Comparable}} = a - b
@trait Cnt <: (Arithmetic, Comparable) begin end
@implement Cnt Int
g(a::V, b::V) where {V <: Cnt} = a - b
t(n, h) = println(n, "\t", try repr(h()) catch e; "RAISES " * first(replace(sprint(showerror, e), r"\s+" => " "), 200) end)
B(T, x) = Base.inferencebarrier(Dynamic{T}(x))
t("at Int", () -> f(3, 1))
t("at two boxes of All{Arithmetic, Comparable}", () -> f(B(All{Arithmetic, Comparable}, 3), B(All{Arithmetic, Comparable}, 1)))
t("at two boxes of a trait under both", () -> g(B(Cnt, 3), B(Cnt, 1)))
