module TBTypes
using TraitWorld, TBCore
export SparseB
struct SparseB; nz::Float64; end
@implement Mat SparseB begin entry(m) = m.nz end
@joint_owners TBSparse
end
