# The Opus review of FT-T2, probe R3: the equality family at kept forms of two different sets (traits §10.6, "one unit").
using TraitWorld, Test
E, O, I = Dynamic{Base.Equatable}, Dynamic{Ordered}, Dynamic{IntegerLike}
run(f) = try repr(f()) catch e; string("raises ", typeof(e)) end
for (nm, f) in (("E(1) == O(1)", () -> E(1) == O(1)), ("isequal(E(1), O(1))", () -> isequal(E(1), O(1))),
                ("O(1) == E(1)", () -> O(1) == E(1)), ("I(1) == O(1)", () -> I(1) == O(1)), ("E(1) == I(1)", () -> E(1) == I(1)),
                ("hash(E(1)) == hash(O(1))", () -> hash(E(1)) == hash(O(1))), ("O(1) == 1", () -> O(1) == 1),
                ("typeof(O(1) == O(1))", () -> typeof(O(1) == O(1))), ("isless(E(1), O(2))", () -> isless(E(1), O(2))))
    println(rpad(nm, 28), run(f))
end
amb = filter(p -> any(m -> m.name in (:(==), :isequal, :isless, :hash), p), Test.detect_ambiguities(Base; recursive = false))
println("ambiguities of ==, isequal, isless, hash in Base: ", length(amb))
for p in first(amb, 8); println("  ", p[1].sig, "  |  ", p[2].sig); end
