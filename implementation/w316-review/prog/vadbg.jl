# w316-review (E-680): why a vararg at the set returns the failed member's result (variants2.jl `varg`): the code of
# the caller and of the vararg method at the members, the library's answers, the hook's counts (run with
# JULIA_MEMBER_CHECKS_REPORT=2), and the same with the vararg method called through `Base.invokelatest`.
using TraitWorld
@trait Grow begin
    gsz(x::Grow)::Int
end
struct FW{P}; x::P; end
gsz(w::FW) = 1.5
@implement Grow FW{P} where {P}
struct GW{P}; x::P; end
gsz(w::GW) = 2
@implement Grow GW{P} where {P}
va(xs::Grow...) = gsz(xs[1])
varg(n) = va(FW(n), GW(n))
va1(xs::Grow...) = gsz(xs[1])
answer(T) = let r = get(TraitWorld._CHECKED, (T, Grow), missing); r === missing ? "none" : r === nothing ? "passed" : "failed" end
flat(c) = first(replace(string(c), '\n' => ' ', r"\s+" => ' '), 600)
r = try repr(varg(3)) catch e; "raised " * first(sprint(showerror, e), 80) end
println("vadbg: varg(3) ", r, "; answer at FW ", answer(FW{Int64}), "; at GW ", answer(GW{Int64}))
println("vadbg: varg typed ", flat(code_typed(varg, (Int,))[1]))
println("vadbg: va typed at (FW, GW) ", flat(code_typed(va, (FW{Int64}, GW{Int64}))[1]))
r2 = try repr(Base.invokelatest(va1, FW(3), GW(3))) catch e; "raised " * first(sprint(showerror, e), 80) end
println("vadbg: va1 by a dynamic call: ", r2)
r3 = try repr(Base.invokelatest(va1, FW(3))) catch e; "raised " * first(sprint(showerror, e), 80) end
println("vadbg: va1 at FW alone by a dynamic call: ", r3)
println("vadbg: method of va ", which(va, (FW{Int64}, GW{Int64})).sig, "; specializations ", [mi.specTypes for mi in Base.specializations(which(va, (FW{Int64}, GW{Int64})))])
