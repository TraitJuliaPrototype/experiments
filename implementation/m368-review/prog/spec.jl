# The review of m368 (E-853): identity by the declared types, beyond the type cache: a compiled instance found by types that
# are equal only through a membership (`jl_specializations_get_linfo` asks `jl_types_equal`), used after the membership ends.
using TraitWorld
@trait PP; struct A1 end; @implement PP A1
struct E1 end; @implement PP E1
struct E2 end; @implement PP E2
@noinline h(t) = t[1] isa PP ? length(string(t)) : -1
@noinline h2(t) = t[1] isa PP ? length(string(t)) : -1
w1(r) = h(r[]); w2(r) = h(r[]); w3(r) = h2(r[])
call(f, a...) = Base.invokelatest(f, a...)
mis(f) = [mi.specTypes.parameters[2] for mi in Base.specializations(only(methods(f)))]
call(w1, Ref{Tuple{PP}}((A1(),)))                       # an instance at Tuple{PP}
println("before: ", call(w2, Ref{Tuple{Union{PP,E1}}}((E1(),))) > 0, " ", call(w3, Ref{Tuple{Union{PP,E2}}}((E2(),))) > 0)
println("one type? ", Tuple{Union{PP,E1}} === Tuple{PP}, "  instances of h ", call(mis, h), " of h2 ", call(mis, h2))
delete_membership(PP, E1); delete_membership(PP, E2)
println("after, each wants -1: a caller from before ", call(w2, Ref{Tuple{Union{PP,E1}}}((E1(),))), "  h2's ", call(w3, Ref{Tuple{Union{PP,E2}}}((E2(),))), "  dynamic ", call(h, (E1(),)), " ", call(h2, (E2(),)))
w4(r) = h(r[]); println("a caller made after: ", call(w4, Ref{Tuple{Union{PP,E1}}}((E1(),))), "  instances ", call(mis, h))
# and the other way round: the instance at the union first, then one at the set
struct E3 end; @implement PP E3
@noinline k(t) = t[1] isa E3 ? 1 : 2
u1(r) = k(r[]); u2(r) = k(r[])
println("union first: ", call(u1, Ref{Tuple{Union{PP,E3}}}((E3(),))), call(u2, Ref{Tuple{PP}}((A1(),))), " ", call(mis, k)); delete_membership(PP, E3)
println("after: ", call(u1, Ref{Tuple{Union{PP,E3}}}((E3(),))), call(u2, Ref{Tuple{PP}}((A1(),))))
