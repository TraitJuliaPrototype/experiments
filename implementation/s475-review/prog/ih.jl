# a set with parameters under a set through an entry whose bound names a trait (`jl_instance_holds`): the order rests on no type's
# membership, so it is the same before the type joins, while it is in, and after; and calls follow it at once
using TraitWorld
@trait Q; @trait R; @trait P{E}; @trait R2{E}; @trait PB{E<:R}; struct HT end; struct HU end; struct M end; struct N end; struct A end
ms(a, b) = try (Base.invokelatest(Base.morespecific, a, b), Base.invokelatest(Base.morespecific, b, a)) catch e; nameof(typeof(e)) end
at(f, x) = try Base.invokelatest(f, x) catch e; e isa MethodError ? (occursin("ambiguous", sprint(showerror, e)) ? :A : :M) : nameof(typeof(e)) end
@implement P{HT} M; @implement R2{HT} M; @implement Q P{T} where {T<:R}; @implement R2{T} P{T} where {T<:R}
a(::P{HT}) = 1; a(::Union{Q,A}) = 2; b(::Union{Q,A}) = 2; b(::P{HT}) = 1; v(::Vector{<:P{HT}}) = 1; v(::Vector{<:Union{Q,A}}) = 2
c(::P{HT}) = 1; c(::Union{R2{HT},A}) = 2
d(::P{E}) where {E} = 1; d(::Q) = 2; e(::P{E}) where {E<:R} = 1; e(::Q) = 2
F = (a, b, v, c, d, e); xs = (M(), M(), [M()], M(), M(), M())
dy = Any[Core.eval(Main, :(r -> $f(r[1]))) for f in F]; st = Any[Core.eval(Main, :(x -> $f(x))) for f in F]
sg = [(Tuple{P{HT}}, Tuple{Q}), (Tuple{P{HT}}, Tuple{Union{Q,A}}), (Tuple{P{HU}}, Tuple{Q}), (Tuple{P{HT}}, Tuple{R2{HT}}), (Tuple{P{E}} where E, Tuple{Q}), (Tuple{P{E}} where E<:R, Tuple{Q})]
show_(n) = println(rpad(n, 26), join([ms(p...) for p in sg], " "), "\n", rpad("", 26), join([(at(f, x), at(s, x), at(d, Any[x])) for (f, s, d, x) in zip(F, st, dy, xs)], " "))
show_("HT not in R"); @implement R HT; show_("HT in R"); delete_membership(R, HT); show_("HT taken back"); @implement R HT; show_("HT in again")
# a family whose own parameter is bounded by a trait: the instance exists, its bound's membership ends
@implement Q PB{T} where {T<:R}; @implement PB{HT} N; g(::PB{HT}) = 1; g(::Union{Q,A}) = 2
println("PB{HT} against Q          ", ms(Tuple{PB{HT}}, Tuple{Q}), " ", at(g, N())); t = Tuple{PB{HT}}; delete_membership(R, HT)
println("its bound's member ended  ", ms(t, Tuple{Q}), " ", ms(t, Tuple{Union{Q,A}}))
