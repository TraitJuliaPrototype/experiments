module Bm424   # m424: code compiled into the image while HT is no member of Q (its application raises) and Mem is one
using TraitWorld, Am424
export HT, make, tried, made, makemem, triedmem, invq
struct HT <: AT; x::Int; end
make(x::HT) = Foo{HT}(x).v.x
tried(x::HT) = try; Foo{HT}(x); "made"; catch; "raises"; end
h(x) = 1; h(x::Q) = 2
invq(x::HT) = invoke(h, Tuple{Q}, x)
makemem(x::Mem) = Foo{Mem}(x).v.x
triedmem(x::Mem) = try; Foo{Mem}(x); "made"; catch; "raises"; end
for f in (make, tried, invq); try f(HT(1)) catch end; precompile(f, (HT,)); end
for f in (makemem, triedmem); f(Mem(1)); end
end
