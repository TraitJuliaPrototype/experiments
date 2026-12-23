# `jl_instance_holds` in the order: the set above has a parameter bounded by a trait (R2{E<:R}), its entry is R2{T} for P{T}
using TraitWorld
ms(a, b) = try (Base.invokelatest(Base.morespecific, a, b), Base.invokelatest(Base.morespecific, b, a)) catch e; nameof(typeof(e)) end
at(f, x) = try Base.invokelatest(f, x) catch e; e isa MethodError ? (occursin("ambiguous", sprint(showerror, e)) ? :A : :M) : nameof(typeof(e)) end
@trait R; struct HT end; struct HU end; struct M end; struct A end; @implement R HT; @implement R HU
@trait R2{E<:R}; @trait P{E}; @trait PB{E<:R}
@implement P{HT} M; @implement PB{HT} M
for (n, e) in (("R2{T} P{T} where T<:R", :(@implement R2{T} P{T} where {T<:R})), ("R2{T} PB{T}", :(@implement R2{T} PB{T} where {T<:R})))
    try Core.eval(Main, e); println(n, "  made") catch x; println(n, "  ", first(split(sprint(showerror, x), "\n"))) end
end
f(::P{HT}) = 1; f(::Union{R2{HT},A}) = 2; g(::Union{R2{HT},A}) = 2; g(::PB{HT}) = 1
sg = (Tuple{P{HT}}, Tuple{R2{HT}}, Tuple{PB{HT}}, Tuple{Union{R2{HT},A}}, Tuple{P{HU}}, Tuple{R2{HU}}, Tuple{Vector{<:PB{HT}}}, Tuple{Vector{<:R2{HT}}})
cf(x) = f(x); cg(x) = g(x)
show_(n) = println(rpad(n, 22), "P,R2 ", ms(sg[1], sg[2]), "  PB,R2 ", ms(sg[3], sg[2]), "  P,U ", ms(sg[1], sg[4]), "  PB,U ", ms(sg[3], sg[4]), "  HU ", ms(sg[5], sg[6]), "  Vector ", ms(sg[7], sg[8]), "  calls ", (at(f, M()), at(cf, M()), at(g, M()), at(cg, M())))
show_("HT in R"); delete_membership(R, HT); show_("HT not in R")
f2(::P{HT}) = 1; f2(::Union{typeof(sin),A}) = 2; f(::P{HT}) = 1; show_("a method again"); @implement R HT; show_("HT in R again")
