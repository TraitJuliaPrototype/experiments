# ops: does the library load, and do the laws hold over Base's members?
using TraitWorld
for (X, xs) in ((FloatLike, Any[1.5, -0.0, Inf, NaN, 2f0, Float16(3), big"1.5"]), (Elementary, Any[1.5, 2f0, big"1.5"]), (IntegerLike, Any[3, Int8(-4), typemin(Int8), 0x05, big(7)]), (Bounded, Any[3, Int8(-4)]), (Arithmetic, Any[1//2, 1 + 2im]), (Comparable, Any["a", "b", 'a', :a, :b, true, false]))
    println(X, ": "); foreach(f -> println("  ", f), first(check_laws(X, xs), 20))
end
println(TraitWorld.operations(1.5)); println(TraitWorld.contract(IntegerLike))
