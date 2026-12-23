# E-903 (c): what is left not transitive with the rule: a chain whose first link is a pair of closed types that plain
# Julia's union rule orders, and whose last is an intersection with a closed part. The error's text, the matches, and
# what each caller gets.
using TraitWorld
@trait PP
abstract type AV end; abstract type AW <: AV end; struct V1 <: AW end; struct A1 end
@implement PP V1
q(::Union{A1,V1}) = :union; q(::AW) = :aw; q(::Core.All{AV,PP}) = :all
println("matches at V1: ", [m.method.sig.parameters[2] for m in Base._methods_by_ftype(Tuple{typeof(q),V1}, -1, Base.get_world_counter())])
try q(V1()) catch e; println("direct: ", first(split(sprint(showerror, e), '\n'))); end
qw(r::Ref{AW}) = q(r[])
try println("compiled at AW: ", qw(Ref{AW}(V1()))) catch e; println("compiled at AW: ", first(split(sprint(showerror, e), '\n'))); end
println("isambiguous(union, all): ", Base.isambiguous(methods(q)[1], methods(q)[3]), " ", Base.isambiguous(methods(q)[1], methods(q)[2]), " ", Base.isambiguous(methods(q)[2], methods(q)[3]))
for m in methods(q); println("   ", m.sig); end
# without the middle method: the two that are unordered
q2(::Union{A1,V1}) = :union; q2(::Core.All{AV,PP}) = :all
try println("two methods, direct: ", q2(V1())) catch e; println("two methods, direct: ", first(split(sprint(showerror, e), '\n'))); end
# the same chain with a trait in the last place only through a union
q3(::Union{A1,V1}) = :union; q3(::AW) = :aw; q3(::Union{AW,PP}) = :wide
println("q3 order: union before AW ", Base.morespecific(Tuple{typeof(q3),Union{A1,V1}}, Tuple{typeof(q3),AW}), ", AW before Union{AW,PP} ", Base.morespecific(Tuple{typeof(q3),AW}, Tuple{typeof(q3),Union{AW,PP}}), ", union before Union{AW,PP} ", Base.morespecific(Tuple{typeof(q3),Union{A1,V1}}, Tuple{typeof(q3),Union{AW,PP}}))
try println("q3 direct: ", q3(V1())) catch e; println("q3 direct: ", first(split(sprint(showerror, e), '\n'))); end
