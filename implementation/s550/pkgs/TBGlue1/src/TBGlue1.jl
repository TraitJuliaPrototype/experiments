# breaks the tie, fully typed
module TBGlue1
using TraitWorld, TBCore, TBDiag, TBTypes, TBSparse
import TBCore
@enforce_fully_typed @trait_module
TBCore.mul(a::DiagA, b::SparseB) = a.d * b.nz
end
