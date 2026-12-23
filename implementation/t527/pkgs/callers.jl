val(x::Q) = x.v
f1(h) = (h.u::Q).v
f2(r) = (r.t::Tuple{Q,Int})[1].v
f3(b) = (y = b ? A(1) : B(2.5); (y::Q).v)
f4(h) = invoke(val, Tuple{Q}, h.u)
global gq::Q = A(1)
f5(h) = setglobal!(@__MODULE__, :gq, h.u).v
f6(h) = (y = h.u; y isa Q ? y.v : -1)
f7(h) = val(h.u)
g1(x::FAM) = 1; g1(x) = 2; f8(v) = g1(v)
g2(x::Tuple{Q,Int}) = x[1].v; g2(x) = -2; f9(r) = g2(r.t)
const CALLS = Any[(f1, HU(B(2.5))), (f2, Tup((B(2.5), 1))), (f3, false), (f4, HU(B(2.5))), (f5, HU(B(2.5))), (f6, HU(B(2.5))), (f7, HU(B(2.5))), (f8, [1.0]), (f9, Tup((B(2.5), 1)))]
ask(f, x) = try r = Base.invokelatest(f, x); string(r) catch e; e isa Union{TypeError,MethodError} ? "raises" : string(typeof(e)) end
answers() = join([ask(f, x) for (f, x) in CALLS], " ")
