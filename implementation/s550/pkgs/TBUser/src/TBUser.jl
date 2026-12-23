# built with the tie: its image holds code compiled with "ambiguous" for the call
module TBUser
using TraitWorld, TBCore, TBDiag, TBTypes, TBSparse
use(a, b) = gram(a, b)
answer() = try string(use(DiagA(2.0), SparseB(3.0))) catch e; string(typeof(e)) end
answer()
end
