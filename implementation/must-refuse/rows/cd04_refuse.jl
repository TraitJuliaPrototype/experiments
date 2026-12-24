# CD4 (chk2): another package's declared function at a type of its trait, the argument of two types
(id = "CD4", way = "another package's declared function at a type of its trait, the argument of two types", finding = "chk2", expect = :refuse, deviation = "T-247",
 package = raw"""
module N_CD4T
using TraitWorld
@enforce_fully_typed @trait_module
export Tr, op, f2, f3
@trait Tr begin
    op(x::Tr, n::Int)::Int
end
@implement Tr Int64 begin
    op(x, n) = n
end
@implement Tr String begin
    op(x, n) = n
end
f2(x::Tr, n::Int)::Int = n
f3(x::Tr, n::Int)::Int = n
f3(x::Tr, n::String)::Int = 2
end
module N_CD4
using TraitWorld, ..N_CD4T
@enforce_fully_typed @trait_module
export g
g(x::Int, r::Union{Int, Nothing})::Int = f2(x, r)
end
""",
 check = (:holds, raw"""try N_CD4.g(1, nothing); true catch; false end"""))
