# ne9-review: the cases of mkpkgs-ne9r.py (packages Z…), included by probe.jl
ZB(i, f = "e") = "d(h::A$i)::Int = h.x > 9 ? $f(h) : 1"
ZI(T) = "Base.:(==)(a::$T, b::$T)::Bool = a.x == b.x; Base.hash(a::$T, h::UInt)::UInt = hash(a.x, h); @implement Base.Equatable $T"
for (i, chg) in ((1, "ZPl.low(x::Int) = ZPl.bad(x)"), (2, "using ZPl; " * ZI("A2")), (3, "@eval ZPl const GTAG = 1"), (4, "@eval ZPl low(x) = bad(x)"), (5, "ZPl.later(x::A5) = 1"),
                 (6, "ZPl.two(x, y::Int) = 1"), (7, "Base.delete_method(only(methods(ZPl.del)))"), (8, "TraitWorld.delete_membership(Base.Equatable, A8; by = ZAdd)"), (9, "ZPl.later(x::A9) = 1"))
    l = i == 8 ? "Z8, ZPl, ZAdd" : "Z$i, ZPl"
    c("Z$i", l, [Symbol(:Z, i)], chg, l, ZB(i)); c("Z$(i)two", l, [Symbol(:Z, i)], ["", chg], l, ZB(i)); c("none-Z$i", l, [Symbol(:Z, i)], ["", ""], l, ZB(i))
end
c("Z1pir", "Z1, ZPl, ZPir", [:Z1], "", "Z1, ZPl", ZB(1)); c("Z1pirfirst", "ZPir, ZPl, Z1", [:Z1], "", "Z1, ZPl", ZB(1))
for (P, f) in (("ZE1", "a"), ("ZE2", "z"), ("ZE3", "a"))
    c(P, "$P, ZPl", [Symbol(P)], "ZPl.low(x::Int) = ZPl.bad(x)", "$P, ZPl", ZB(1, f)); c("$(P)two", "$P, ZPl", [Symbol(P)], ["", "ZPl.low(x::Int) = ZPl.bad(x)"], "$P, ZPl", ZB(1, f))
    c("$(P)pir", "$P, ZPl, ZPir", [Symbol(P)], "", "$P, ZPl", ZB(1, f)); c("none-$P", "$P, ZPl", [Symbol(P)], ["", ""], "$P, ZPl", ZB(1, f))
end
