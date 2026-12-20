# w316-review (E-680): the cross-package way, from the package images (JULIA_LOAD_PATH names the package directory).
using TraitWorld, PkgB316, PkgA316
run1(f, x) = try repr(f(x)) catch e; "raised " * first(replace(sprint(showerror, e), '\n' => ' '), 160) end
answer(T) = let r = get(TraitWorld._CHECKED, (T, PkgA316.Grow), missing); r === missing ? "none" : r === nothing ? "passed" : "failed" end
origin(m) = something(Base.pkgorigins[Base.PkgId(m)].cachepath, "source")
for f in (PkgB316.use_a, PkgB316.use_b, PkgB316.use_good)
    println("crosspkg: ", nameof(f), ": inferred ", Base.return_types(f, (Int,))[1], "; (3): ", run1(f, 3), "; again: ", run1(f, 3),
            "; the answer at FW{Int64}: ", answer(PkgA316.FW{Int64}), ", at GW{Int64}: ", answer(PkgA316.GW{Int64}))
end
println("crosspkg: PkgB316 loaded from ", basename(origin(PkgB316)), "; PkgA316 from ", basename(origin(PkgA316)))
