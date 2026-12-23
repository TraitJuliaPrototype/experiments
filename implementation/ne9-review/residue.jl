# what the fuzz leaves: the verdict, and Julia's own inference at the types and at the constants
using TraitWorld
const B = TraitWorld.Bounds
module FR; using TraitWorld; @trait_module
j1() = join(+); j2() = join(missing, ()); c1() = cmp(Int, Int); f1() = foldl(Int, "12"); r1() = repr("a", nothing); s1() = split("12", +); st() = strip(nothing, "a"); w1() = widen(+); m1() = max(Int, Int); l1() = Int < Int
end
ms = Method[only(methods(getglobal(FR, n))) for n in (:j1, :j2, :c1, :f1, :r1, :s1, :st, :w1, :m1, :l1)]
r = B.check_bounds(FR; ms, root = FR)
for v in r.verdicts
    f = getglobal(FR, v.method.name)
    err = try Base.invokelatest(f); nothing catch e; typeof(e) end
    println(rpad(v.method.name, 4), rpad(v.verdict, 9), "Julia: ", only(Base.return_types(f, ())), ", ", Base.infer_exception_type(f, ()), "; run: ", err)
end
