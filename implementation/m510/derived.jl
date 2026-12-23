# m510 (E-885): the order of two methods where a set joins another as a derived pattern (`Q P{T} where T<:R`), in 24 histories: the
# methods made before answer as those made after.      derived.jl
using TraitWorld
bad = 0; n = 0
for (i, (z, late, second)) in enumerate(Iterators.product(("P{HT}", "P{<:R}", "P{<:Union{HT,HU}}", "P"), (true, false), ("A", "Int", "A2{HT}")))
    m = Module(Symbol(:N, i)); ev(s) = Core.eval(m, Meta.parse("begin; $s; end"))
    Core.eval(m, :(using TraitWorld)); foreach(s -> Core.eval(m, Meta.parse(s)), ["@trait Q", "@trait R", "@trait P{E}", "struct HT end", "struct HU end", "struct M end", "struct A end", "struct A2{T} end", "struct B end", "@implement Q B", "@implement P{HT} M"])
    U = "Union{Q,$second}"; f(k) = "a$k(x::$z) = 1; a$k(x::$U) = 2; b$k(x::$U) = 2; b$k(x::$z) = 1; o$k(x::T) where {T<:$z} = 1; o$k(x::T) where {T<:$U} = 2; v$k(x::Vector{<:$z}) = 1; v$k(x::Vector{<:$U}) = 2; t$k(x::$z, y) = 1; t$k(x::$U, y) = 2; c$k(x) = a$k(x)"
    q(k) = (g(s) = try Core.eval(m, Meta.parse(s)) catch e; nameof(typeof(e)) end; [g("a$k(M())"), g("b$k(M())"), g("o$k(M())"), g("v$k([M()])"), g("t$k(M(), 1)"), g("c$k(M())")])
    ev(f("")); q("")
    fam, el = "@implement Q P{T} where {T<:R}", "@implement R HT"
    for s in (late ? (fam, el) : (el, fam)); Core.eval(m, Meta.parse(s)); end
    ev(f("n")); old, new = q(""), q("n"); global n += 1
    old == new || (global bad += 1; println((z, late, second), " old ", old, " new ", new))
    Core.eval(m, Meta.parse("delete_membership(R, HT)")); ev(f("d")); old, new = q(""), q("d")
    old == new || (global bad += 1; println((z, late, second), " taken back: old ", old, " new ", new))
end
println(n, " histories, wrong ", bad)
