# breaks the same tie another way
module TBGlue2
using TraitWorld, TBCore, TBDiag, TBTypes, TBSparse
import TBCore
@enforce_fully_typed @trait_module
TBCore.mul(a::DiagA, b::SparseB) = 100.0
end
