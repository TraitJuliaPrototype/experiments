# a package that changes what A's and B's code reaches: a method for A's function at Base's types
module KrC
using KrA, KrB
KrA.helper(x::Int) = Base.inferencebarrier(x) + 1
end
