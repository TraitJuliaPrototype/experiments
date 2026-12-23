# a plain package with the same method, which does not load TBSparse: there is no tie where it is built
module TBEarly
using TraitWorld, TBCore, TBDiag, TBTypes
import TBCore
TBCore.mul(a::DiagA, b::SparseB) = -1.0
end
