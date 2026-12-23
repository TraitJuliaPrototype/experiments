using TraitWorld
@trait Q; struct J end; struct K end; @implement Q K
f(::Q) = 1; f(::J, xs...) = 2; g(::Q) = 1; g(::J) = 2; h(::Q) = 1; h(::J, xs...) = 2; h(::Int, y) = 3
w(r::Ref{Q}) = f(r[]); v(r::Ref{Q}) = g(r[]); q(r::Ref{Q}) = h(r[])
could(x) = ccall(:jl_set_membership_could, Cint, (Cint,), x)
for F in (f, g, h)
    println(length(Base._methods_by_ftype(Tuple{typeof(F),Q}, -1, Base.get_world_counter())), "  ", [m.method.sig for m in Base._methods_by_ftype(Tuple{typeof(F),Q}, -1, Base.get_world_counter())])
end
println(typeintersect(Tuple{Q}, Tuple{J}), " ", typeintersect(Tuple{Q}, Tuple{J,Vararg}))
println(code_typed(w, (Ref{Q},))); println(code_typed(v, (Ref{Q},)))
w(Ref{Q}(K())); m = which(f, (Q,)); mi = first(Base.specializations(m)); println(mi, " ", isdefined(mi, :backedges) ? mi.backedges : nothing, " only ", m.dispatch_status)
@implement Q J
println("after ", w(Ref{Q}(J())), " ", v(Ref{Q}(J())), " ", f(J()))
