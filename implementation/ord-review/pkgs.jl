# pkgs.jl <load order…>: packages whose images hold cycles over both policies; values against the formula, and how much of the images' code is valid after the loads.
for p in ARGS; Core.eval(Main, :(using $(Symbol(p)): $(Symbol(p)))); end
L = "OrL" in ARGS ? 2 : 1; F = "OrLF" in ARGS ? 20 : 10
import OrP, OrF, OrO
r(n) = n <= 0 ? L : r(n - 1) + L + r2(n - 1); r2(n) = n <= 0 ? F : r(n - 1); s(n) = n <= 0 ? L : 2s(n - 1) + F
function live(M); a = b = 0; for nm in names(M; all = true); f = getglobal(M, nm); f isa Function || continue; for m in methods(f), mi in Base.specializations(m); m.module === M || continue; ci = isdefined(mi, :cache) ? mi.cache : nothing
    while ci !== nothing; a += 1; b += ci.max_world == typemax(UInt); ci = isdefined(ci, :next) ? ci.next : nothing; end; end; end; "$b/$a"; end
st = join([string(M, " ", live(M)) for M in (OrP, OrF, OrO)], ", ")
got = Base.invokelatest(() -> (OrO.o(1), OrO.k(), OrO.q(1), OrO.t(1))); want = (r(3), r(2), L + r2(2), s(2))
println(rpad(join(ARGS, " "), 22), got == want ? "right" : "WRONG $got want $want", "  valid at load: ", st)
