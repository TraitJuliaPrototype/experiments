module RUse   # m424-review: code compiled into an image while HT is no member of Q
using TraitWorld, RCol
export HT, direct, viafun, nospecfoo
struct HT; x::Int; end
direct(x::HT) = Col{Q,Vector{HT}}([x]).v[1].x
@noinline coltype(@nospecialize(V::Type)) = Col{Q,V}
viafun(x::HT) = coltype(Vector{HT})([x]).v[1].x
nospecfoo(x::HT) = Foo{HT}(x).v.x
for f in (direct, viafun, nospecfoo); try f(HT(1)) catch end; precompile(f, (HT,)); end
end
