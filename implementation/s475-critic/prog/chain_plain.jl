# E-903 (d): plain Julia's own chain that is not transitive at a common value (the stage's brute force names it):
# Union{A1,A2} before Union{A1,A2,V1} before Union{A1,AW}, the first not before the third. What a call at A1 gets.
abstract type AV end; abstract type AW <: AV end; struct V1 <: AW end; struct A1 end; struct A2 end
r(::Union{A1,A2}) = 1; r(::Union{A1,A2,V1}) = 2; r(::Union{A1,AW}) = 3
ms = collect(methods(r)); sg(m) = m.sig.parameters[2]
for a in ms, b in ms; a === b || println("   ", rpad(sg(a), 22), " before ", rpad(sg(b), 22), ": ", Base.morespecific(a, b)); end
println("matches at A1: ", [sg(m.method) for m in Base._methods_by_ftype(Tuple{typeof(r),A1}, -1, Base.get_world_counter())])
try println("direct: ", r(A1())) catch e; println("direct: ", first(split(sprint(showerror, e), '\n'))); end
rw(x::Ref{Any}) = r(x[])
try println("compiled at Any: ", rw(Ref{Any}(A1()))) catch e; println("compiled at Any: ", first(split(sprint(showerror, e), '\n'))); end
