# order2.jl <fresh|chain> [depth] : one concrete number. `chain`: before its membership, a call of `x ^ n`, `inv`, `abs2` is reached through functions by facts and plain in turn (finding 661: such a callee, more than four deep, is typed `Any` and kept so).
using TraitWorld; import NumBare; const W = NumBare.W
TraitWorld.report_pirates!(false)
const DEPTH = parse(Int, get(ARGS, 2, "6"))
module PM end
module FM; using TraitWorld; @trait_module; end
for (nm, op) in ((:pow, :(x -> x^2 + x^3)), (:pw, :(Base.:^)), (:iv, :(Base.inv)), (:a2, :(Base.abs2)))
    for k in 1:DEPTH
        M, O = isodd(k) ? (FM, PM) : (PM, FM); f = Symbol(nm, k)
        body = Base.invokelatest() do; k == 1 ? (nm === :pow || nm === :pw ? :(Base.:^(x, n)) : :($op(x))) : Expr(:call, getglobal(O, Symbol(nm, k - 1)), :x, :n) end
        Core.eval(M, Expr(:(=), Expr(:call, f, :x, :(n::Int)), body)); Core.eval(M, Expr(:public, f))
    end
end
top(nm) = getglobal(isodd(DEPTH) ? FM : PM, Symbol(nm, DEPTH))
if ARGS[1] == "chain"; for nm in (:pw, :iv, :a2); println("  ran ", nm, ": ", Base.invokelatest(top(nm), W(3.0), 2)); end; end
for (f, tt) in ((^, Tuple{W, Int}), (inv, Tuple{W}), (abs2, Tuple{W})); println("INFERRED ", f, " ", Base.infer_return_type(f, tt)); end
fs = (^, inv, abs2, hypot, max, min, one, sign); was = Set(m for f in fs for m in methods(f))
pow(x, n) = try string(x^n) catch e; string("raises ", nameof(typeof(e))) end
println("BEFORE W(2)^-1: ", pow(W(2.0), -1))
r = try Core.eval(Main, :(@implement FloatLike W)); "member" catch e; first(sprint(showerror, e), 400) end; println(r)
println("WRITTEN ", sort([string(m.name) for f in fs for m in Base.invokelatest(methods, f) if !(m in was)])); println("AFTER  W(2)^-1: ", Base.invokelatest(pow, W(2.0), -1))
