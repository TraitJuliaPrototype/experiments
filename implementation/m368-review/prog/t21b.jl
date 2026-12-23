using TraitWorld
@trait QQ; struct A1 end
struct A2 end; @implement QQ A2
@trait Z; struct M end; @implement Z M
h(x::Z) = 1; h(x::Union{QQ,A1}) = 2
@implement QQ Z
call(f, x...) = Base.invokelatest(f, x...)
println("Z<:QQ ", call(<:, Z, QQ), "  Z more specific ", call(Base.morespecific, Tuple{Z}, Tuple{Union{QQ,A1}}), " reverse ", call(Base.morespecific, Tuple{Union{QQ,A1}}, Tuple{Z}), " Z against QQ ", call(Base.morespecific, Tuple{Z}, Tuple{QQ}), call(Base.morespecific, Tuple{QQ}, Tuple{Z}))
println("first dynamic ", [call(h, M()) for _ in 1:3])
lk(T) = [m.method.sig.parameters[2] for m in Base._methods_by_ftype(T, -1, Base.get_world_counter())]
println("lookup at M ", call(lk, Tuple{typeof(h),M}), " at the union ", call(lk, Tuple{typeof(h),Union{A1,QQ}}), " at QQ ", call(lk, Tuple{typeof(h),QQ}), " at Any ", call(lk, Tuple{typeof(h),Any}))
W = Base.RefValue{Union{A1,QQ}}; v(r) = h(r[])
println("compiled at the union ", call(v, W(M())), call(v, W(M()))); println("dynamic ", call(h, M()))
println(call(code_typed, v, Tuple{W}))
k(x::Union{QQ,A1}) = 2; k(x::Z) = 1; v2(r) = k(r[])
println("k, defined after the join: ", call(k, M()), " compiled ", call(v2, W(M())), call(lk, Tuple{typeof(k),Union{A1,QQ}}))
k3(x::Z) = 1; k3(x::Union{QQ,A1}) = 2; v3(r) = k3(r[])
println("k3, defined after the join, Z first: ", call(k3, M()), " compiled ", call(v3, W(M())), call(lk, Tuple{typeof(k3),Union{A1,QQ}}))
k4(x::QQ) = 2; k4(x::Z) = 1; v4(r) = k4(r[])
println("k4, at QQ alone: ", call(k4, M()), " compiled ", call(v4, W(M())), call(lk, Tuple{typeof(k4),Union{A1,QQ}}))
