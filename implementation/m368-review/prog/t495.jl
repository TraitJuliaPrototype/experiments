# A set that joins a set reverses the order of two methods made before (finding 495): each line a first call.
using TraitWorld
@trait QQ; struct A1 end
struct A2 end; @implement QQ A2
@trait Z; struct M end; @implement Z M
call(f, x...) = try Base.invokelatest(f, x...) catch e; nameof(typeof(e)) end
bits(f) = [(m.sig.parameters[2], Int(m.dispatch_status), length(filter(!isnothing, [isassigned(m.interferences, i) ? m.interferences[i] : nothing for i in 1:length(m.interferences)]))) for m in methods(f)]
a(x::Z) = 1; a(x::Union{QQ,A1}) = 2
b(x::Union{QQ,A1}) = 2; b(x::Z) = 1
c(x::Z) = 1; c(x::QQ) = 2
d(x::Z, y) = 1; d(x::Union{QQ,A1}, y) = 2
e(x::Vector{<:Z}) = 1; e(x::Vector{<:Union{QQ,A1}}) = 2
g(x::Union{Z,Int}) = 1; g(x::Union{QQ,A1}) = 2
o(x::T) where {T<:Z} = 1; o(x::T) where {T<:Union{QQ,A1}} = 2
println("order before: Z over the union ", Base.morespecific(Tuple{Z}, Tuple{Union{QQ,A1}}), ", the union over Z ", Base.morespecific(Tuple{Union{QQ,A1}}, Tuple{Z}))
println("a before: ", call(bits, a))
@implement QQ Z
println("order after:  Z over the union ", call(Base.morespecific, Tuple{Z}, Tuple{Union{QQ,A1}}), ", the union over Z ", call(Base.morespecific, Tuple{Union{QQ,A1}}, Tuple{Z}))
println("a after: ", call(bits, a))
println("first calls after the join, each wants 1: a ", call(a, M()), " b (other order) ", call(b, M()), " c (no union) ", call(c, M()), " d ", call(d, M(), 1), " e ", call(e, [M()]), " g ", call(g, M()), " o ", call(o, M()))
a2(x::Z) = 1; a2(x::Union{QQ,A1}) = 2
println("a2, defined after the join: ", call(a2, M()))
println("which(a, M) ", call(which, a, Tuple{M}).sig)
