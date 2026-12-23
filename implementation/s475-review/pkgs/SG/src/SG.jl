module SG
using TraitWorld, SM, SF
import SF: f3, f5, f6
f3(::Union{Q,EM}) = :u; f5(::Q) = :q; f6(::Union{EM,R}, ::SD) = :usd
g3(x) = f3(x); g5(x) = f5(x); g6(x, y) = f6(x, y); g3(EM()); g5(EM()); try g6(BV(), SD()) catch end; g3(GW()); g5(GW())
end
