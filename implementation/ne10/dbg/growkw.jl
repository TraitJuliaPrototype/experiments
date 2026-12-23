# the backtrace of an exception the pass catches: growkw.jl
using TraitWorld
const B = TraitWorld.Bounds
module W; using TraitWorld
w(t::Tuple{})::Int = 1
w(t::Tuple{Int})::Int = 1
p(n::Int; t = ())::Int = (n <= 0 ? (w(t); return 1) : p(n - 1; t = (t..., 1)); 1)
e(x::Int)::Int = p(x)
end
src = read(joinpath(pkgdir(TraitWorld), "src", "bounds.jl"), String)
Core.eval(B, quote const LASTBT = Ref{Any}(); end)
@eval Base function showerror(io::IO, ex::TypeError)
    $B.LASTBT[] = catch_backtrace(); print(io, "TypeError")
end
r = B.check_bounds(W; ms = [only(methods(W.e))], root = W)
for v in r.verdicts, f in v.faults; println(f.kind, " ", f.what); end
isassigned(B.LASTBT) && Base.show_backtrace(stdout, B.LASTBT[])
