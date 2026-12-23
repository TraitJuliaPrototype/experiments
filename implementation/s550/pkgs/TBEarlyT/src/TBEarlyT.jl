# the same, fully typed: refused where it is built
module TBEarlyT
using TraitWorld, TBCore, TBDiag, TBTypes
import TBCore
@enforce_fully_typed @trait_module
TBCore.mul(a::DiagA, b::SparseB) = -1.0
end
