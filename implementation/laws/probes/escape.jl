# 1254: typeintersect raises at types made before a removal, and code that catches the error does not: the compiler takes typeintersect for a question that cannot raise.
using TraitWorld
@trait X
abstract type A end
struct W{T<:X,Q} end
@implement X A
a = W{A}; b = W{<:Any,<:Int}
delete_membership(X, A)
println(try typeintersect(a, b) catch; :caught end)
caught(a, b) = try typeintersect(a, b) catch; :caught end
println(try string(caught(a, b)) catch e; string("escapes the catch around it: ", nameof(typeof(e))) end)
