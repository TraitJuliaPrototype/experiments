module TBSparse
using TraitWorld, TBCore, TBTypes
import TBCore
@enforce_fully_typed @trait_module
TBCore.mul(a::Mat, b::SparseB) = b.nz * entry(a)
end
