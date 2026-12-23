module TBDiag
using TraitWorld, TBCore
import TBCore
@enforce_fully_typed @trait_module
export DiagA
struct DiagA; d::Float64; end
@implement Mat DiagA begin entry(m) = m.d end
TBCore.mul(a::DiagA, b::Mat) = a.d * entry(b)
end
