# CD10 (chk2): another package's function with a method for each part of the argument
(id = "CD10", way = "another package's function with a method for each part of the argument", finding = "chk2", expect = :pass,
 package = raw"""
module N_CD10T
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
module N_CD10
using TraitWorld, ..N_CD10T
@enforce_fully_typed @trait_module
export g
g(x::Dynamic{Tr}, r::Union{Int, String})::Int = f3(x, r)
end
""",
 check = (:holds, raw"""try N_CD10.g(Dynamic{N_CD10T.Tr}(1), "a") == 2 || error(); true catch; false end"""))
